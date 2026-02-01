//
//  ChatViewModel.swift
//  Xinsi
//
//  Created by Jeremy Shi on 2026/1/26.
//

import Foundation
import Supabase
import SwiftUI
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var inputMessage: String = ""
    @Published var isUploading: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    let target: Target
    private let supabase = SupabaseManager.shared
    private var realtimeChannel: RealtimeChannelV2?
    
    init(target: Target) {
        self.target = target
        Task {
            await loadMessages()
            await subscribeToRealtime()
        }
    }
    
    deinit {
        Task { [weak self] in
            await self?.realtimeChannel?.unsubscribe()
        }
    }
    
    func loadMessages() async {
        isLoading = true
        do {
            let fetchedMessages = try await supabase.fetchMessages(targetId: target.id)
            self.messages = fetchedMessages
        } catch {
            self.errorMessage = "加载消息失败: \(error.localizedDescription)"
            print("Error loading messages: \(error)")
        }
        isLoading = false
    }
    
    func sendMessage() async {
        guard !inputMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let contentToSend = inputMessage
        inputMessage = "" // Clear input immediately
        
        do {
            let newMessage = try await supabase.sendMessage(
                targetId: target.id,
                role: "user",
                content: contentToSend,
                type: "text"
            )
            // Manual update
            if !self.messages.contains(where: { $0.id == newMessage.id }) {
                self.messages.append(newMessage)
            }
        } catch {
            self.errorMessage = "发送失败: \(error.localizedDescription)"
            // Restore input if failed
            inputMessage = contentToSend
        }
    }
    
    func sendImage(data: Data) async {
        isUploading = true
        print("Starting image upload...")
        
        // 1. Compress Image
        // Attempt to compress to JPEG with 0.6 quality to reduce size
        var processedData = data
        if let image = UIImage(data: data),
           let compressed = image.jpegData(compressionQuality: 0.6) {
            print("Compressed image from \(data.count) to \(compressed.count) bytes")
            processedData = compressed
        }
        
        do {
            let publicURL = try await supabase.uploadImage(data: processedData)
            print("Image uploaded successfully: \(publicURL)")
            
            let newMessage = try await supabase.sendMessage(
                targetId: target.id,
                role: "user",
                content: publicURL,
                type: "image"
            )
            print("Message saved to DB: \(newMessage.id)")
            
            // Manual update to UI immediately
            if !self.messages.contains(where: { $0.id == newMessage.id }) {
                self.messages.append(newMessage)
            }
        } catch {
            print("Image send failed: \(error)")
            self.errorMessage = "图片发送失败: \(error.localizedDescription)"
        }
        isUploading = false
    }
    
    private func subscribeToRealtime() async {
        // 1. 使用更简单的频道名称，避免特殊字符导致的连接问题
        // 不要用 target.id 做频道名，直接用 'room1' 或 'chat'，依靠 filter 来筛选数据
        let channel = supabase.client.realtimeV2.channel("chat_room")
        realtimeChannel = channel

        // 2. 设置过滤器：只监听当前 Target 的消息
        // Important: Create the stream BEFORE subscribing
        let insertions = await channel.postgresChange(
            InsertAction.self,
            table: "messages",
            filter: "target_id=eq.\(target.id)"
        )
        
        // 3. 消费数据流 (必须在 subscribe 之前启动 Task 监听，或者确保顺序)
        // 注意：Supabase Swift V2 的 API 允许先创建流再订阅。
        // 但为了防止 "You cannot call postgresChange after joining the channel" 错误，
        // 必须确保 postgresChange 是在 subscribe 之前调用的（代码顺序上已经是了）。
        // 如果依然报错，可能是重复调用的问题。我们先按正确顺序启动监听。
        
        Task {
            for await insertion in insertions {
                print("🔔 收到 Realtime 事件!") // 看到这句说明连接成功
                
                do {
                    // 自定义解码器 (你现在的代码这部分是对的，保持不变)
                    let decoder = JSONDecoder()
                    let formatter = ISO8601DateFormatter()
                    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                    
                    decoder.dateDecodingStrategy = .custom { decoder in
                        let container = try decoder.singleValueContainer()
                        let dateString = try container.decode(String.self)
                        
                        if let date = formatter.date(from: dateString) { return date }
                        
                        formatter.formatOptions = [.withInternetDateTime]
                        if let date = formatter.date(from: dateString) { return date }
                        
                        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(dateString)")
                    }
                    
                    let newMessage = try insertion.decodeRecord(as: Message.self, decoder: decoder)
                    print("✅ 解码成功: \(newMessage.content)")
                    
                    Task { @MainActor in
                        // 只有当本地列表里没有这条消息时才添加
                        if !self.messages.contains(where: { $0.id == newMessage.id }) {
                            withAnimation {
                                self.messages.append(newMessage)
                            }
                            print("📲 UI 已刷新")
                        } else {
                            print("⚠️ 消息已存在，跳过刷新")
                        }
                    }
                } catch {
                    print("❌ 解码失败: \(error)")
                    // 🚨 如果这里打印 'keyNotFound' 或 data 为空，那就是上面说的 RLS 权限问题！
                }
            }
        }
        
        // 4. 最后才订阅
        let status = await channel.subscribe()
        print("📡 Realtime Status: \(status)")
    }
}
