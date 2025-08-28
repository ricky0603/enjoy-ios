//
//  Transcription.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Transcription {
    @Attribute(.unique) var id: UUID = UUID()
    var text: String = ""
    var language: String = "en"
    var engine: TranscriptionEngine = .whisper
    var words: [WordTiming] = []
    var confidence: Double = 0.0
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    @Relationship(inverse: \Audio.transcription) var audio: Audio?
    @Relationship(inverse: \Video.transcription) var video: Video?
    @Relationship(inverse: \Recording.transcription) var recording: Recording?
    
    enum TranscriptionEngine: String, Codable {
        case whisper = "whisper"
        case azure = "azure"
        case apple = "apple"
        case manual = "manual"
    }
    
    init(text: String, language: String = "en", engine: TranscriptionEngine = .whisper) {
        self.text = text
        self.language = language
        self.engine = engine
    }
}

// Word timing for synchronized display
struct WordTiming: Codable {
    let word: String
    let startTime: Double
    let endTime: Double
    let confidence: Double
}