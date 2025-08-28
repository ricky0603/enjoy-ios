//
//  Video.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Video {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var fileURL: String = ""
    var duration: Int = 0 // in seconds
    var thumbnailData: Data?
    var resolution: String = "1080p"
    var language: String = "en"
    var subtitles: [String] = [] // Available subtitle languages
    var metadata: [String: String] = [:]
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var lastPlayedAt: Date?
    var playbackProgress: Double = 0.0
    var isDownloaded: Bool = false
    var sourceType: SourceType = .local
    var sourceURL: String?
    var youtubeVideoId: String?
    
    @Relationship(deleteRule: .cascade) var transcription: Transcription?
    @Relationship(deleteRule: .cascade) var recordings: [Recording] = []
    @Relationship(deleteRule: .cascade) var segments: [Segment] = []
    @Relationship(deleteRule: .cascade) var notes: [Note] = []
    
    enum SourceType: String, Codable {
        case local = "local"
        case youtube = "youtube"
        case ted = "ted"
        case web = "web"
    }
    
    init(title: String, fileURL: String, duration: Int = 0) {
        self.title = title
        self.fileURL = fileURL
        self.duration = duration
    }
    
    func updateProgress(_ progress: Double) {
        self.playbackProgress = progress
        self.lastPlayedAt = Date()
        self.updatedAt = Date()
    }
}