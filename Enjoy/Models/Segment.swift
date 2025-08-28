//
//  Segment.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftData

@Model
final class Segment {
    @Attribute(.unique) var id: UUID = UUID()
    var startTime: Double = 0.0
    var endTime: Double = 0.0
    var text: String = ""
    var translation: String?
    var order: Int = 0
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    @Relationship(inverse: \Audio.segments) var audio: Audio?
    @Relationship(inverse: \Video.segments) var video: Video?
    @Relationship(deleteRule: .cascade) var recordings: [Recording] = []
    @Relationship(deleteRule: .cascade) var notes: [Note] = []
    
    init(startTime: Double, endTime: Double, text: String, order: Int = 0) {
        self.startTime = startTime
        self.endTime = endTime
        self.text = text
        self.order = order
    }
    
    var duration: Double {
        endTime - startTime
    }
}