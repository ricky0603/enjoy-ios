//
//  Recording.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Recording {
    @Attribute(.unique) var id: UUID = UUID()
    var fileURL: String = ""
    var duration: Int = 0 // in seconds
    var waveformData: Data?
    var createdAt: Date = Date()
    var referenceText: String = ""
    var isReference: Bool = false
    
    @Relationship(inverse: \Audio.recordings) var audio: Audio?
    @Relationship(inverse: \Video.recordings) var video: Video?
    @Relationship(inverse: \Segment.recordings) var segment: Segment?
    @Relationship(deleteRule: .cascade) var assessment: PronunciationAssessment?
    @Relationship(deleteRule: .cascade) var transcription: Transcription?
    
    init(fileURL: String, duration: Int = 0, referenceText: String = "") {
        self.fileURL = fileURL
        self.duration = duration
        self.referenceText = referenceText
    }
}