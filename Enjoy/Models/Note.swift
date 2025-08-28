//
//  Note.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Note {
    @Attribute(.unique) var id: UUID = UUID()
    var content: String = ""
    var type: NoteType = .general
    var tags: [String] = []
    var color: String = "blue"
    var isBookmarked: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    @Relationship(inverse: \Audio.notes) var audio: Audio?
    @Relationship(inverse: \Video.notes) var video: Video?
    @Relationship(inverse: \Segment.notes) var segment: Segment?
    @Relationship var vocabulary: [Vocabulary] = []
    
    enum NoteType: String, Codable {
        case general = "general"
        case vocabulary = "vocabulary"
        case grammar = "grammar"
        case pronunciation = "pronunciation"
        case culture = "culture"
    }
    
    init(content: String, type: NoteType = .general) {
        self.content = content
        self.type = type
    }
    
    func addTag(_ tag: String) {
        if !tags.contains(tag) {
            tags.append(tag)
            updatedAt = Date()
        }
    }
    
    func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
        updatedAt = Date()
    }
}