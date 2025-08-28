//
//  Conversation.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Conversation {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var type: ConversationType = .practice
    var language: String = "en"
    var agent: AIAgent = .defaultAgent
    var systemPrompt: String?
    var configuration: [String: String] = [:]
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var lastMessageAt: Date?
    var isArchived: Bool = false
    var isPinned: Bool = false
    
    @Relationship(deleteRule: .cascade) var messages: [Message] = []
    
    enum ConversationType: String, Codable {
        case practice = "practice"
        case translation = "translation"
        case explanation = "explanation"
        case chat = "chat"
        case assessment = "assessment"
    }
    
    init(title: String, type: ConversationType = .practice, agent: AIAgent = .defaultAgent) {
        self.title = title
        self.type = type
        self.agent = agent
    }
    
    func addMessage(_ message: Message) {
        messages.append(message)
        lastMessageAt = Date()
        updatedAt = Date()
    }
}

// AI Agent configuration
struct AIAgent: Codable {
    let name: String
    let model: String
    let avatar: String?
    let personality: String?
    let voice: String?
    let temperature: Double
    
    static let defaultAgent = AIAgent(
        name: "Assistant",
        model: "gpt-4o-mini",
        avatar: nil,
        personality: "helpful and friendly language teacher",
        voice: "alloy",
        temperature: 0.7
    )
    
    static let teacherAgent = AIAgent(
        name: "Teacher",
        model: "gpt-4o",
        avatar: "person.fill",
        personality: "professional and patient language instructor",
        voice: "nova",
        temperature: 0.5
    )
}