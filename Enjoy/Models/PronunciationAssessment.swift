//
//  PronunciationAssessment.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class PronunciationAssessment {
    @Attribute(.unique) var id: UUID = UUID()
    var overallScore: Double = 0.0
    var accuracyScore: Double = 0.0
    var fluencyScore: Double = 0.0
    var completenessScore: Double = 0.0
    var pronunciationScore: Double = 0.0
    var engine: AssessmentEngine = .azure
    var referenceText: String = ""
    var recognizedText: String = ""
    var phonemes: [PhonemeAssessment] = []
    var words: [WordAssessment] = []
    var createdAt: Date = Date()
    var feedback: String?
    var suggestions: [String] = []
    
    @Relationship(inverse: \Recording.assessment) var recording: Recording?
    @Relationship(inverse: \Message.assessment) var message: Message?
    
    enum AssessmentEngine: String, Codable {
        case azure = "azure"
        case custom = "custom"
    }
    
    init(referenceText: String, engine: AssessmentEngine = .azure) {
        self.referenceText = referenceText
        self.engine = engine
    }
    
    func calculateOverallScore() {
        let scores = [accuracyScore, fluencyScore, completenessScore, pronunciationScore]
        let validScores = scores.filter { $0 > 0 }
        if !validScores.isEmpty {
            overallScore = validScores.reduce(0, +) / Double(validScores.count)
        }
    }
    
    func generateFeedback() {
        var feedbackParts: [String] = []
        
        if overallScore >= 80 {
            feedbackParts.append("Excellent pronunciation!")
        } else if overallScore >= 60 {
            feedbackParts.append("Good pronunciation with room for improvement.")
        } else {
            feedbackParts.append("Keep practicing to improve your pronunciation.")
        }
        
        if accuracyScore < 70 {
            feedbackParts.append("Focus on pronouncing each sound clearly.")
        }
        
        if fluencyScore < 70 {
            feedbackParts.append("Try to speak more smoothly without long pauses.")
        }
        
        if completenessScore < 100 {
            feedbackParts.append("Make sure to pronounce all words in the text.")
        }
        
        feedback = feedbackParts.joined(separator: " ")
    }
}

struct PhonemeAssessment: Codable {
    let phoneme: String
    let score: Double
    let startTime: Double
    let endTime: Double
}

struct WordAssessment: Codable {
    let word: String
    let score: Double
    let startTime: Double
    let endTime: Double
    let errorType: String?
}