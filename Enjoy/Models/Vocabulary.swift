//
//  Vocabulary.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Vocabulary {
    @Attribute(.unique) var id: UUID = UUID()
    var word: String = ""
    var meaning: String = ""
    var translation: String?
    var pronunciation: String?
    var partOfSpeech: String?
    var examples: [String] = []
    var synonyms: [String] = []
    var antonyms: [String] = []
    var tags: [String] = []
    var difficulty: Difficulty = .intermediate
    var masteryLevel: Int = 0 // 0-100
    var reviewCount: Int = 0
    var lastReviewedAt: Date?
    var nextReviewAt: Date?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var isFavorite: Bool = false
    var context: String? // Where the word was encountered
    var audioURL: String?
    
    @Relationship(inverse: \Note.vocabulary) var notes: [Note] = []
    
    enum Difficulty: String, Codable {
        case beginner = "beginner"
        case intermediate = "intermediate"
        case advanced = "advanced"
    }
    
    init(word: String, meaning: String, difficulty: Difficulty = .intermediate) {
        self.word = word
        self.meaning = meaning
        self.difficulty = difficulty
    }
    
    func addExample(_ example: String) {
        examples.append(example)
        updatedAt = Date()
    }
    
    func updateMastery(correct: Bool) {
        reviewCount += 1
        lastReviewedAt = Date()
        
        if correct {
            masteryLevel = min(100, masteryLevel + 10)
        } else {
            masteryLevel = max(0, masteryLevel - 5)
        }
        
        // Calculate next review date based on spaced repetition
        let daysUntilNextReview = calculateNextReviewInterval()
        nextReviewAt = Calendar.current.date(byAdding: .day, value: daysUntilNextReview, to: Date())
        
        updatedAt = Date()
    }
    
    private func calculateNextReviewInterval() -> Int {
        // Simple spaced repetition algorithm
        switch masteryLevel {
        case 0..<20: return 1
        case 20..<40: return 2
        case 40..<60: return 4
        case 60..<80: return 7
        case 80..<100: return 14
        default: return 30
        }
    }
}