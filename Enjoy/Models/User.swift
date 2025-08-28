//
//  User.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class User {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String = ""
    var email: String?
    var avatarData: Data?
    var nativeLanguage: String = "zh"
    var targetLanguage: String = "en"
    var proficiencyLevel: ProficiencyLevel = .intermediate
    var dailyGoalMinutes: Int = 30
    var preferences: [String: String] = [:]
    var statistics: LearningStatistics = LearningStatistics()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var lastActiveAt: Date = Date()
    var isPremium: Bool = false
    var subscriptionExpiresAt: Date?
    
    enum ProficiencyLevel: String, Codable {
        case beginner = "beginner"
        case elementary = "elementary"
        case intermediate = "intermediate"
        case upperIntermediate = "upper_intermediate"
        case advanced = "advanced"
        case fluent = "fluent"
    }
    
    init(name: String, nativeLanguage: String = "zh", targetLanguage: String = "en") {
        self.name = name
        self.nativeLanguage = nativeLanguage
        self.targetLanguage = targetLanguage
    }
    
    func updateActivity() {
        lastActiveAt = Date()
        updatedAt = Date()
    }
}

struct LearningStatistics: Codable {
    var totalMinutesLearned: Int = 0
    var totalWordsLearned: Int = 0
    var totalSessionsCompleted: Int = 0
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastLearningDate: Date?
    var weeklyProgress: [Int] = [0, 0, 0, 0, 0, 0, 0] // Last 7 days
    var monthlyProgress: [Int] = [] // Last 30 days
    
    mutating func recordSession(minutes: Int, wordsLearned: Int) {
        totalMinutesLearned += minutes
        totalWordsLearned += wordsLearned
        totalSessionsCompleted += 1
        
        let today = Calendar.current.startOfDay(for: Date())
        if let lastDate = lastLearningDate {
            let daysSinceLastSession = Calendar.current.dateComponents([.day], from: lastDate, to: today).day ?? 0
            
            if daysSinceLastSession == 1 {
                currentStreak += 1
                longestStreak = max(longestStreak, currentStreak)
            } else if daysSinceLastSession > 1 {
                currentStreak = 1
            }
        } else {
            currentStreak = 1
        }
        
        lastLearningDate = today
        
        // Update weekly progress
        weeklyProgress[0] = minutes
        // Shift array for next day
        for i in (1..<7).reversed() {
            weeklyProgress[i] = weeklyProgress[i-1]
        }
    }
}