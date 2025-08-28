//
//  MediaService.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import AVFoundation
import SwiftUI
import Combine

// MARK: - Media Service Protocol

protocol MediaServiceProtocol {
    func playAudio(from url: URL) async throws
    func playVideo(from url: URL) async throws
    func pausePlayback()
    func resumePlayback()
    func seekTo(time: TimeInterval)
    func getCurrentTime() -> TimeInterval
    func getDuration() -> TimeInterval
    func setPlaybackRate(_ rate: Float)
}

// MARK: - Media Service Implementation

@MainActor
class MediaService: NSObject, ObservableObject, MediaServiceProtocol {
    static let shared = MediaService()
    
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var playbackRate: Float = 1.0
    @Published var currentMedia: MediaItem?
    @Published var waveformData: [Float] = []
    
    private var player: AVPlayer?
    private var timeObserver: Any?
    private var cancellables = Set<AnyCancellable>()
    
    private override init() {
        super.init()
        setupAudioSession()
        setupNotifications()
    }
    
    // MARK: - Public Methods
    
    func playAudio(from url: URL) async throws {
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        
        currentMedia = MediaItem(url: url, type: .audio)
        
        setupTimeObserver()
        player?.play()
        isPlaying = true
        
        // Extract waveform data asynchronously
        Task {
            await extractWaveform(from: url)
        }
    }
    
    func playVideo(from url: URL) async throws {
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        
        currentMedia = MediaItem(url: url, type: .video)
        
        setupTimeObserver()
        player?.play()
        isPlaying = true
    }
    
    func pausePlayback() {
        player?.pause()
        isPlaying = false
    }
    
    func resumePlayback() {
        player?.play()
        isPlaying = true
    }
    
    func seekTo(time: TimeInterval) {
        let cmTime = CMTime(seconds: time, preferredTimescale: 1000)
        player?.seek(to: cmTime)
        currentTime = time
    }
    
    func getCurrentTime() -> TimeInterval {
        return player?.currentTime().seconds ?? 0
    }
    
    func getDuration() -> TimeInterval {
        return player?.currentItem?.duration.seconds ?? 0
    }
    
    func setPlaybackRate(_ rate: Float) {
        player?.rate = rate
        playbackRate = rate
        if rate > 0 {
            isPlaying = true
        }
    }
    
    func skipForward(seconds: TimeInterval = 10) {
        let newTime = min(getCurrentTime() + seconds, getDuration())
        seekTo(time: newTime)
    }
    
    func skipBackward(seconds: TimeInterval = 10) {
        let newTime = max(getCurrentTime() - seconds, 0)
        seekTo(time: newTime)
    }
    
    // MARK: - Private Methods
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func setupTimeObserver() {
        // Remove existing observer
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
        }
        
        // Create new observer
        let interval = CMTime(seconds: 0.1, preferredTimescale: 1000)
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            self?.currentTime = time.seconds
            
            if let duration = self?.player?.currentItem?.duration.seconds,
               !duration.isNaN {
                self?.duration = duration
            }
        }
    }
    
    private func setupNotifications() {
        NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)
            .sink { [weak self] _ in
                self?.handlePlaybackEnded()
            }
            .store(in: &cancellables)
    }
    
    private func handlePlaybackEnded() {
        isPlaying = false
        currentTime = 0
        
        // Notify completion
        NotificationCenter.default.post(name: .mediaPlaybackCompleted, object: nil)
    }
    
    private func extractWaveform(from url: URL) async {
        // Simplified waveform extraction
        guard let asset = try? AVAudioFile(forReading: url) else { return }
        
        let format = asset.processingFormat
        let frameCount = UInt32(asset.length)
        let channelCount = format.channelCount
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        
        do {
            try asset.read(into: buffer)
            
            guard let floatData = buffer.floatChannelData else { return }
            
            let samples = stride(from: 0, to: Int(frameCount), by: Int(frameCount) / 100).map { index in
                return abs(floatData[0][index])
            }
            
            await MainActor.run {
                self.waveformData = samples
            }
        } catch {
            print("Error extracting waveform: \(error)")
        }
    }
    
    deinit {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
        }
    }
}

// MARK: - Media Item Model

struct MediaItem {
    let id = UUID()
    let url: URL
    let type: MediaType
    let title: String
    let thumbnailImage: UIImage?
    
    enum MediaType {
        case audio
        case video
    }
    
    init(url: URL, type: MediaType, title: String? = nil, thumbnailImage: UIImage? = nil) {
        self.url = url
        self.type = type
        self.title = title ?? url.lastPathComponent
        self.thumbnailImage = thumbnailImage
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let mediaPlaybackCompleted = Notification.Name("mediaPlaybackCompleted")
    static let mediaPlaybackFailed = Notification.Name("mediaPlaybackFailed")
}