import Foundation

struct GreenRedFlags: Codable, Equatable {
    let greenFlags: [String]
    let redFlags: [String]
    
    // Not used in DB yet, but keeping for UI compatibility
    enum CodingKeys: String, CodingKey {
        case greenFlags = "green_flags"
        case redFlags = "red_flags"
    }
}

struct Target: Identifiable, Codable, Equatable {
    // 1. Database Fields (Real)
    let id: UUID
    let nickname: String
    let avatarUrl: String?
    let vibeScore: Int
    let phase: String
    let traits: [String] // Mapped from DB 'tags'
    let status: String? // Optional in DB schema provided
    let createdAt: Date? // Optional to be safe
    
    // 2. UI Fields (Missing in DB - Injected/Mocked)
    let job: String?
    let age: Int?
    let city: String?
    let interestLevelHistory: [Int]
    let flags: GreenRedFlags?
    
    // 3. UI State Fields (Local)
    var lastMessage: String?
    var lastMessageTime: String?
    var isOnline: Bool = false
    
    // 4. CodingKeys - ONLY include fields present in Supabase DB Schema
    enum CodingKeys: String, CodingKey {
        case id
        case nickname
        case avatarUrl = "avatar_url"
        case vibeScore = "vibe_score"
        case phase
        case traits = "tags" // Mapping 'tags' from DB to 'traits' in Swift
        case status
        case createdAt = "created_at"
    }
    
    // 5. Custom Decoding - Inject Mock Data for missing fields
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Decode Real Fields
        id = try container.decode(UUID.self, forKey: .id)
        nickname = try container.decode(String.self, forKey: .nickname)
        avatarUrl = try container.decodeIfPresent(String.self, forKey: .avatarUrl)
        vibeScore = try container.decodeIfPresent(Int.self, forKey: .vibeScore) ?? 0
        phase = try container.decodeIfPresent(String.self, forKey: .phase) ?? "Intro"
        traits = try container.decodeIfPresent([String].self, forKey: .traits) ?? []
        status = try container.decodeIfPresent(String.self, forKey: .status)
        
        // Handle Date decoding (Supabase sends ISO string, Codable might need DateFormatter if not using .iso8601 strategy)
        // Usually Supabase Swift SDK handles .iso8601 automatically.
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
        
        // Inject Mock Data for Missing Fields (to prevent UI crash)
        job = ["设计师", "产品经理", "律师", "学生", "自由职业"].randomElement()
        age = Int.random(in: 20...30)
        city = ["上海", "北京", "深圳", "杭州"].randomElement()
        
        // Generate random curve data for graph
        let baseScore = vibeScore
        interestLevelHistory = (0..<5).map { _ in
            max(0, min(100, baseScore + Int.random(in: -10...10)))
        }
        
        flags = nil // Or inject mock flags if needed
        
        // Initialize local state
        lastMessage = nil
        lastMessageTime = nil
        isOnline = Bool.random()
    }
    
    // Default init for creating manual mocks (used in Previews or Tests)
    init(id: UUID = UUID(), nickname: String, avatarUrl: String? = nil, job: String? = nil, age: Int? = nil, city: String? = nil, vibeScore: Int, phase: String, interestLevelHistory: [Int] = [], traits: [String] = [], flags: GreenRedFlags? = nil, lastMessage: String? = nil, lastMessageTime: String? = nil, isOnline: Bool = false) {
        self.id = id
        self.nickname = nickname
        self.avatarUrl = avatarUrl
        self.vibeScore = vibeScore
        self.phase = phase
        self.traits = traits
        self.status = "active"
        self.createdAt = Date()
        
        self.job = job
        self.age = age
        self.city = city
        self.interestLevelHistory = interestLevelHistory
        self.flags = flags
        
        self.lastMessage = lastMessage
        self.lastMessageTime = lastMessageTime
        self.isOnline = isOnline
    }
}

// Helper to determine status based on vibe score or phase
extension Target {
    var statusColor: String { // Returning hex string or enum case name
        if vibeScore >= 80 { return "highInterest" }
        if vibeScore >= 50 { return "mediumInterest" }
        return "risk"
    }
    
    var phaseDisplay: String {
        // Map backend phase to UI string
        switch phase {
        case "Crush": return "阶段 2: 暧昧"
        case "Dating": return "阶段 3: 约会"
        case "Talking": return "阶段 1: 接触"
        default: return "阶段 0: 未知"
        }
    }
    
    var isNewLead: Bool {
        // If vibe score is 0, consider it a new lead
        return vibeScore == 0
    }
    
    var isRisk: Bool {
        return vibeScore < 40 && vibeScore > 0
    }
}
