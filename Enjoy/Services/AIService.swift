//
//  AIService.swift
//  Enjoy
//
//  Created on 2024
//

import Foundation
import Combine

// MARK: - AI Service Protocol

protocol AIServiceProtocol {
    func chat(_ message: String, conversation: Conversation?) async throws -> AsyncStream<String>
    func transcribe(audioURL: URL) async throws -> String
    func translate(text: String, from: String, to: String) async throws -> String
    func assessPronunciation(audioURL: URL, referenceText: String) async throws -> PronunciationAssessment
    func generateSpeech(text: String, voice: String?) async throws -> URL
}

// MARK: - AI Service Implementation

actor AIService: AIServiceProtocol {
    static let shared = AIService()
    
    private let openAIKey: String
    private let azureKey: String
    private let azureRegion: String
    
    private let session = URLSession.shared
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private init() {
        // Load API keys from secure storage or config
        self.openAIKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
        self.azureKey = ProcessInfo.processInfo.environment["AZURE_SPEECH_KEY"] ?? ""
        self.azureRegion = ProcessInfo.processInfo.environment["AZURE_REGION"] ?? "eastus"
    }
    
    // MARK: - Chat with OpenAI
    
    func chat(_ message: String, conversation: Conversation?) async throws -> AsyncStream<String> {
        let messages = await buildChatMessages(message: message, conversation: conversation)
        
        let request = OpenAIRequest(
            model: conversation?.agent.model ?? "gpt-4o-mini",
            messages: messages,
            temperature: conversation?.agent.temperature ?? 0.7,
            stream: true
        )
        
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(openAIKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try encoder.encode(request)
        
        return AsyncStream { continuation in
            Task {
                do {
                    let (bytes, _) = try await session.bytes(for: urlRequest)
                    
                    for try await line in bytes.lines {
                        if line.hasPrefix("data: ") {
                            let jsonString = String(line.dropFirst(6))
                            if jsonString == "[DONE]" {
                                continuation.finish()
                                break
                            }
                            
                            if let data = jsonString.data(using: .utf8),
                               let response = try? decoder.decode(OpenAIStreamResponse.self, from: data),
                               let content = response.choices.first?.delta.content {
                                continuation.yield(content)
                            }
                        }
                    }
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
    
    // MARK: - Transcription
    
    func transcribe(audioURL: URL) async throws -> String {
        // Use iOS Speech Recognition API or Whisper API
        let url = URL(string: "https://api.openai.com/v1/audio/transcriptions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(openAIKey)", forHTTPHeaderField: "Authorization")
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add model field
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(using: .utf8)!)
        body.append("whisper-1\r\n".data(using: .utf8)!)
        
        // Add audio file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.m4a\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
        body.append(try Data(contentsOf: audioURL))
        body.append("\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, _) = try await session.data(for: request)
        let response = try decoder.decode(TranscriptionResponse.self, from: data)
        
        return response.text
    }
    
    // MARK: - Translation
    
    func translate(text: String, from: String, to: String) async throws -> String {
        let prompt = "Translate the following text from \(from) to \(to). Only provide the translation, nothing else:\n\n\(text)"
        
        let request = OpenAIRequest(
            model: "gpt-4o-mini",
            messages: [
                OpenAIMessage(role: "system", content: "You are a professional translator."),
                OpenAIMessage(role: "user", content: prompt)
            ],
            temperature: 0.3,
            stream: false
        )
        
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(openAIKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try encoder.encode(request)
        
        let (data, _) = try await session.data(for: urlRequest)
        let response = try decoder.decode(OpenAIResponse.self, from: data)
        
        return response.choices.first?.message.content ?? ""
    }
    
    // MARK: - Pronunciation Assessment
    
    func assessPronunciation(audioURL: URL, referenceText: String) async throws -> PronunciationAssessment {
        // This would integrate with Azure Speech SDK
        // For now, return a mock assessment
        let assessment = PronunciationAssessment(referenceText: referenceText, engine: .azure)
        assessment.overallScore = Double.random(in: 70...95)
        assessment.accuracyScore = Double.random(in: 70...95)
        assessment.fluencyScore = Double.random(in: 70...95)
        assessment.completenessScore = Double.random(in: 90...100)
        assessment.pronunciationScore = Double.random(in: 70...95)
        assessment.recognizedText = referenceText
        assessment.calculateOverallScore()
        assessment.generateFeedback()
        
        return assessment
    }
    
    // MARK: - Text-to-Speech
    
    func generateSpeech(text: String, voice: String? = "alloy") async throws -> URL {
        let url = URL(string: "https://api.openai.com/v1/audio/speech")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(openAIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "model": "tts-1",
            "input": text,
            "voice": voice ?? "alloy"
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, _) = try await session.data(for: request)
        
        // Save to temporary file
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).mp3")
        try data.write(to: tempURL)
        
        return tempURL
    }
    
    // MARK: - Helper Methods
    
    private func buildChatMessages(message: String, conversation: Conversation?) async -> [OpenAIMessage] {
        var messages: [OpenAIMessage] = []
        
        // Add system prompt if available
        if let systemPrompt = conversation?.systemPrompt {
            messages.append(OpenAIMessage(role: "system", content: systemPrompt))
        } else {
            messages.append(OpenAIMessage(role: "system", content: "You are a helpful language learning assistant."))
        }
        
        // Add conversation history (last 10 messages)
        if let conversation = conversation {
            let recentMessages = conversation.messages.suffix(10)
            for msg in recentMessages {
                let role = msg.role == .user ? "user" : "assistant"
                messages.append(OpenAIMessage(role: role, content: msg.content))
            }
        }
        
        // Add current message
        messages.append(OpenAIMessage(role: "user", content: message))
        
        return messages
    }
}

// MARK: - Request/Response Models

struct OpenAIRequest: Codable {
    let model: String
    let messages: [OpenAIMessage]
    let temperature: Double
    let stream: Bool
}

struct OpenAIMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: OpenAIMessage
    }
}

struct OpenAIStreamResponse: Codable {
    let choices: [StreamChoice]
    
    struct StreamChoice: Codable {
        let delta: Delta
    }
    
    struct Delta: Codable {
        let content: String?
    }
}

struct TranscriptionResponse: Codable {
    let text: String
}