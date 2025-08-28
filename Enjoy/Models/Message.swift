//
//  Message.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Message {
    @Attribute(.unique) var id: UUID = UUID()
    var content: String = ""
    var role: Role = .user
    var type: MessageType = .text
    var audioFileURL: String?
    var imageData: Data?
    var metadata: [String: String] = [:]
    var createdAt: Date = Date()
    var isEdited: Bool = false
    var editedAt: Date?
    var tokenCount: Int = 0
    
    @Relationship(inverse: \Conversation.messages) var conversation: Conversation?
    @Relationship(deleteRule: .cascade) var recording: Recording?
    @Relationship(deleteRule: .cascade) var assessment: PronunciationAssessment?
    
    enum Role: String, Codable {
        case user = "user"
        case assistant = "assistant"
        case system = "system"
    }
    
    enum MessageType: String, Codable {
        case text = "text"
        case audio = "audio"
        case image = "image"
        case mixed = "mixed"
    }
    
    init(content: String, role: Role = .user, type: MessageType = .text) {
        self.content = content
        self.role = role
        self.type = type
    }
    
    func edit(newContent: String) {
        self.content = newContent
        self.isEdited = true
        self.editedAt = Date()
    }
}