//
//  Document.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Document {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var content: String = ""
    var type: DocumentType = .article
    var language: String = "en"
    var author: String?
    var source: String?
    var url: String?
    var metadata: [String: String] = [:]
    var readingProgress: Double = 0.0
    var estimatedReadingTime: Int = 0 // in minutes
    var wordCount: Int = 0
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var lastReadAt: Date?
    var isArchived: Bool = false
    var isFavorite: Bool = false
    var tags: [String] = []
    
    @Relationship(deleteRule: .cascade) var notes: [Note] = []
    @Relationship var vocabulary: [Vocabulary] = []
    
    enum DocumentType: String, Codable {
        case article = "article"
        case story = "story"
        case epub = "epub"
        case pdf = "pdf"
        case markdown = "markdown"
        case html = "html"
        case transcript = "transcript"
    }
    
    init(title: String, content: String, type: DocumentType = .article) {
        self.title = title
        self.content = content
        self.type = type
        self.wordCount = content.split(separator: " ").count
        self.estimatedReadingTime = max(1, wordCount / 200) // Assuming 200 words per minute
    }
    
    func updateProgress(_ progress: Double) {
        self.readingProgress = progress
        self.lastReadAt = Date()
        self.updatedAt = Date()
    }
    
    func addTag(_ tag: String) {
        if !tags.contains(tag) {
            tags.append(tag)
            updatedAt = Date()
        }
    }
}