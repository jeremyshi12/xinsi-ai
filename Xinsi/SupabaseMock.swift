//
//  SupabaseMock.swift
//  Xinsi
//
//  Created by Jeremy Shi on 2026/1/26.
//

import Foundation

struct SupabaseMock {
    static let sampleTarget = Target(
        id: UUID(),
        nickname: "CyberGirl_2077",
        avatarUrl: nil,
        job: "NetRunner",
        age: 24,
        city: "Night City",
        vibeScore: 85,
        phase: "Crush",
        interestLevelHistory: [50, 60, 75, 80, 85],
        traits: ["Tech-Savvy", "Mysterious", "Rebellious"],
        flags: GreenRedFlags(greenFlags: ["Independent"], redFlags: ["Trust Issues"]),
        lastMessage: "See you at Afterlife.",
        lastMessageTime: "10m ago",
        isOnline: true
    )
    
    static let sampleMessages: [Message] = [
        Message(
            targetId: sampleTarget.id,
            role: "user",
            content: "Hey, are you free tonight?",
            type: "text",
            createdAt: Date().addingTimeInterval(-3600)
        ),
        Message(
            targetId: sampleTarget.id,
            role: "target",
            content: "Depends on the mission.",
            type: "text",
            createdAt: Date().addingTimeInterval(-3500)
        ),
        Message(
            targetId: sampleTarget.id,
            role: "system",
            content: "She is testing your value. Use a playful neg.",
            type: "text",
            analysis: Analysis(type: "Shit Test", intent: "Check confidence", strategy: "Amused Mastery"),
            createdAt: Date().addingTimeInterval(-3400)
        )
    ]
}
