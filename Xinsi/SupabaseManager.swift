//
//  SupabaseManager.swift
//  Xinsi
//
//  Created by Jeremy Shi on 2026/1/26.
//

import Foundation
import Supabase

class SupabaseManager {
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    // Replace these with your actual Supabase URL and Key
    private let supabaseURL = URL(string: "https://mypkcymxfazidhihriha.supabase.co")!
    private let supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im15cGtjeW14ZmF6aWRoaWhyaWhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkzMDQ2NjEsImV4cCI6MjA4NDg4MDY2MX0.dpFtKsab2hxk-vJ9HJkqLFBezsMmTUWO4a3-9yyeb8M"
    
    private init() {
        self.client = SupabaseClient(
            supabaseURL: supabaseURL,
            supabaseKey: supabaseKey,
            options: SupabaseClientOptions(
                auth: SupabaseClientOptions.AuthOptions(
                    emitLocalSessionAsInitialSession: true
                ),
                realtime: RealtimeClientOptions(
                    heartbeatInterval: 15, // Send heartbeat more frequently (default 30)
                    reconnectDelay: 2,     // Reconnect faster (default 10)
                    timeoutInterval: 20    // Allow longer timeout
                )
            )
        )
    }
    
    // MARK: - Messages
    
    /// Fetch messages for a specific target, ordered by creation time (oldest first)
    func fetchMessages(targetId: UUID) async throws -> [Message] {
        let messages: [Message] = try await client
            .from("messages")
            .select()
            .eq("target_id", value: targetId)
            .order("created_at", ascending: true)
            .execute()
            .value
        
        return messages
    }
    
    /// Send a new message and return the created message
    func sendMessage(targetId: UUID, role: String, content: String, type: String = "text", analysis: Analysis? = nil) async throws -> Message {
        struct NewMessage: Codable {
            let target_id: UUID
            let role: String
            let content: String
            let type: String
            let analysis: Analysis?
        }
        
        let newMessage = NewMessage(
            target_id: targetId,
            role: role,
            content: content,
            type: type,
            analysis: analysis
        )
        
        let result: Message = try await client
            .from("messages")
            .insert(newMessage)
            .select()
            .single()
            .execute()
            .value
            
        return result
    }
    
    /// Upload image to 'chat-images' bucket and return the public URL
    func uploadImage(data: Data) async throws -> String {
        // Sanitize Filename: Force use of UUID to prevent issues with spaces or special chars
        let fileName = "\(UUID().uuidString).jpg"
        let fileOptions = FileOptions(cacheControl: "3600", contentType: "image/jpeg", upsert: false)
        
        try await client.storage
            .from("chat-images")
            .upload(fileName, data: data, options: fileOptions)
        
        let publicURL = try client.storage
            .from("chat-images")
            .getPublicURL(path: fileName)
        
        return publicURL.absoluteString
    }
    
    /// Get channel for messages (without subscribing yet)
    func getMessagesChannel(targetId: UUID) -> RealtimeChannelV2 {
        return client.realtimeV2.channel("public:messages:target_id=eq.\(targetId)")
    }
    
    /// Subscribe to new messages for a target (Deprecated: Use getMessagesChannel + manual subscribe)
    func subscribeToMessages(targetId: UUID) async -> RealtimeChannelV2 {
        let channel = getMessagesChannel(targetId: targetId)
        await channel.subscribe()
        return channel
    }
    
    // MARK: - Targets (Compatibility for HomeViewModel)
    
    func fetchTargets() async throws -> [Target] {
        let targets: [Target] = try await client
            .from("targets")
            .select()
            .order("vibe_score", ascending: false)
            .execute()
            .value
        return targets
    }
    
    func createTarget(name: String, status: String, avatarUrl: String?) async throws {
        struct Profile: Codable {
            let hobbies: [String]
            let personality: String
            let summary: String
        }
        
        struct NewTarget: Codable {
            let id: UUID
            let nickname: String
            let phase: String
            let avatar_url: String?
            let profile: Profile
            let vibe_score: Int
            let status: String
            let tags: [String]
        }
        
        let defaultProfile = Profile(
            hobbies: [],
            personality: "未知",
            summary: "新添加的目标"
        )
        
        let newTarget = NewTarget(
            id: UUID(),
            nickname: name,
            phase: status,
            avatar_url: avatarUrl?.isEmpty == true ? nil : avatarUrl,
            profile: defaultProfile,
            vibe_score: 50, // Default start score
            status: "active",
            tags: []
        )
        
        try await client
            .from("targets")
            .insert(newTarget)
            .execute()
    }
}
