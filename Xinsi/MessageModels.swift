//
//  MessageModels.swift
//  Xinsi
//
//  Created by Jeremy Shi on 2026/1/26.
//

import Foundation

// MARK: - Analysis Model (JSONB)
struct Analysis: Codable, Equatable {
    let type: String?      // e.g. "废物测试", "兴趣指标"
    let intent: String?    // e.g. "对方想测试你的底线"
    let strategy: String?  // e.g. "推拉", "幽默曲解"
}

// MARK: - Message Model
struct Message: Identifiable, Codable, Equatable {
    let id: UUID
    let targetId: UUID
    let role: String       // "user", "target", "system"
    let content: String    // Text content or Image URL
    let type: String       // "text" or "image"
    let analysis: Analysis?
    let createdAt: Date
    
    // Mapping Supabase snake_case to Swift camelCase
    enum CodingKeys: String, CodingKey {
        case id
        case targetId = "target_id"
        case role
        case content
        case type
        case analysis
        case createdAt = "created_at"
    }
    
    // Convenience init for local creation
    init(id: UUID = UUID(), targetId: UUID, role: String, content: String, type: String = "text", analysis: Analysis? = nil, createdAt: Date = Date()) {
        self.id = id
        self.targetId = targetId
        self.role = role
        self.content = content
        self.type = type
        self.analysis = analysis
        self.createdAt = createdAt
    }
    
    // Helper
    var isImage: Bool {
        return type == "image"
    }
}
