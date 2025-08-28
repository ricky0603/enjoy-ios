//
//  StorageService.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Storage Service Protocol

protocol StorageServiceProtocol {
    func saveFile(data: Data, filename: String, directory: StorageDirectory) async throws -> URL
    func loadFile(from url: URL) async throws -> Data
    func deleteFile(at url: URL) async throws
    func fileExists(at url: URL) -> Bool
    func getFileSize(at url: URL) -> Int64?
    func listFiles(in directory: StorageDirectory) async throws -> [URL]
    func getAvailableSpace() -> Int64
}

// MARK: - Storage Service Implementation

actor StorageService: StorageServiceProtocol {
    static let shared = StorageService()
    
    private let fileManager = FileManager.default
    
    enum StorageDirectory: String {
        case documents = "Documents"
        case audio = "Audio"
        case video = "Video"
        case recordings = "Recordings"
        case transcriptions = "Transcriptions"
        case cache = "Cache"
        case temp = "Temp"
        
        var url: URL {
            let baseURL: URL
            switch self {
            case .cache:
                baseURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
            case .temp:
                baseURL = FileManager.default.temporaryDirectory
            default:
                baseURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            }
            
            return baseURL.appendingPathComponent(self.rawValue)
        }
    }
    
    private init() {
        Task {
            await createDirectories()
        }
    }
    
    // MARK: - Public Methods
    
    func saveFile(data: Data, filename: String, directory: StorageDirectory) async throws -> URL {
        let directoryURL = directory.url
        
        // Create directory if it doesn't exist
        if !fileManager.fileExists(atPath: directoryURL.path) {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
        
        let fileURL = directoryURL.appendingPathComponent(filename)
        
        // Write data to file
        try data.write(to: fileURL)
        
        // Set file protection
        try (fileURL as NSURL).setResourceValue(URLFileProtection.complete, forKey: .fileProtectionKey)
        
        return fileURL
    }
    
    func loadFile(from url: URL) async throws -> Data {
        guard fileExists(at: url) else {
            throw StorageError.fileNotFound
        }
        
        return try Data(contentsOf: url)
    }
    
    func deleteFile(at url: URL) async throws {
        guard fileExists(at: url) else {
            throw StorageError.fileNotFound
        }
        
        try fileManager.removeItem(at: url)
    }
    
    func fileExists(at url: URL) -> Bool {
        return fileManager.fileExists(atPath: url.path)
    }
    
    func getFileSize(at url: URL) -> Int64? {
        guard let attributes = try? fileManager.attributesOfItem(atPath: url.path) else {
            return nil
        }
        
        return attributes[.size] as? Int64
    }
    
    func listFiles(in directory: StorageDirectory) async throws -> [URL] {
        let directoryURL = directory.url
        
        guard fileManager.fileExists(atPath: directoryURL.path) else {
            return []
        }
        
        let contents = try fileManager.contentsOfDirectory(at: directoryURL, 
                                                          includingPropertiesForKeys: [.fileSizeKey, .creationDateKey],
                                                          options: [.skipsHiddenFiles])
        
        return contents.sorted { url1, url2 in
            let date1 = (try? url1.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
            let date2 = (try? url2.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? Date.distantPast
            return date1 > date2
        }
    }
    
    func getAvailableSpace() -> Int64 {
        let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        do {
            let values = try documentDirectory.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            return values.volumeAvailableCapacityForImportantUsage ?? 0
        } catch {
            return 0
        }
    }
    
    // MARK: - Media File Operations
    
    func saveMediaFile(from sourceURL: URL, type: MediaType) async throws -> URL {
        let directory: StorageDirectory = type == .audio ? .audio : .video
        let filename = "\(UUID().uuidString).\(sourceURL.pathExtension)"
        
        let data = try Data(contentsOf: sourceURL)
        return try await saveFile(data: data, filename: filename, directory: directory)
    }
    
    func compressMedia(at url: URL, quality: CompressionQuality) async throws -> URL {
        // Implement media compression using AVFoundation
        // This is a placeholder for actual implementation
        return url
    }
    
    func generateThumbnail(for videoURL: URL) async throws -> UIImage {
        // Generate thumbnail from video using AVAssetImageGenerator
        // This is a placeholder for actual implementation
        return UIImage(systemName: "play.rectangle.fill")!
    }
    
    // MARK: - Cache Management
    
    func clearCache() async throws {
        let cacheURL = StorageDirectory.cache.url
        
        guard fileManager.fileExists(atPath: cacheURL.path) else { return }
        
        let contents = try fileManager.contentsOfDirectory(at: cacheURL,
                                                          includingPropertiesForKeys: nil,
                                                          options: [.skipsHiddenFiles])
        
        for fileURL in contents {
            try fileManager.removeItem(at: fileURL)
        }
    }
    
    func getCacheSize() async throws -> Int64 {
        let cacheURL = StorageDirectory.cache.url
        
        guard fileManager.fileExists(atPath: cacheURL.path) else { return 0 }
        
        let contents = try fileManager.contentsOfDirectory(at: cacheURL,
                                                          includingPropertiesForKeys: [.fileSizeKey],
                                                          options: [.skipsHiddenFiles])
        
        var totalSize: Int64 = 0
        for fileURL in contents {
            if let size = getFileSize(at: fileURL) {
                totalSize += size
            }
        }
        
        return totalSize
    }
    
    // MARK: - Private Methods
    
    private func createDirectories() async {
        let directories: [StorageDirectory] = [.documents, .audio, .video, .recordings, .transcriptions, .cache, .temp]
        
        for directory in directories {
            let url = directory.url
            if !fileManager.fileExists(atPath: url.path) {
                do {
                    try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
                } catch {
                    print("Failed to create directory \(directory.rawValue): \(error)")
                }
            }
        }
    }
    
    // MARK: - Export/Import
    
    func exportFile(at url: URL) async throws -> URL {
        // Copy file to a shareable location
        let exportDirectory = fileManager.temporaryDirectory.appendingPathComponent("Export")
        try fileManager.createDirectory(at: exportDirectory, withIntermediateDirectories: true)
        
        let exportURL = exportDirectory.appendingPathComponent(url.lastPathComponent)
        try fileManager.copyItem(at: url, to: exportURL)
        
        return exportURL
    }
    
    func importFile(from url: URL, to directory: StorageDirectory) async throws -> URL {
        let filename = url.lastPathComponent
        let data = try Data(contentsOf: url)
        
        return try await saveFile(data: data, filename: filename, directory: directory)
    }
}

// MARK: - Supporting Types

enum StorageError: LocalizedError {
    case fileNotFound
    case insufficientSpace
    case invalidFileType
    case compressionFailed
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "The requested file was not found."
        case .insufficientSpace:
            return "Insufficient storage space available."
        case .invalidFileType:
            return "Invalid file type."
        case .compressionFailed:
            return "Failed to compress the media file."
        }
    }
}

enum MediaType {
    case audio
    case video
}

enum CompressionQuality {
    case low
    case medium
    case high
    case original
}

// MARK: - File Size Formatter

extension Int64 {
    var formattedSize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useBytes, .useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: self)
    }
}