//
//  EnjoyApp.swift
//  Enjoy
//
//  Created on 2024
//

import SwiftUI
import SwiftData

@main
struct EnjoyApp: App {
    @StateObject private var appState = AppState()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Audio.self,
            Video.self,
            Recording.self,
            Transcription.self,
            Conversation.self,
            Message.self,
            Note.self,
            Document.self,
            PronunciationAssessment.self,
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .none // Will enable later
        )
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    init() {
        configureAppearance()
        setupAudioSession()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environment(\.colorScheme, appState.colorScheme)
                .onAppear {
                    appState.checkFirstLaunch()
                }
        }
        .modelContainer(sharedModelContainer)
        .commands {
            // Add menu commands for macOS compatibility
            CommandGroup(replacing: .newItem) {
                Button("Import Media...") {
                    appState.showingImportSheet = true
                }
                .keyboardShortcut("i", modifiers: [.command])
            }
        }
    }
    
    private func configureAppearance() {
        // Configure global appearance
        UINavigationBar.appearance().prefersLargeTitles = true
        UITableView.appearance().separatorStyle = .none
    }
    
    private func setupAudioSession() {
        // Configure audio session for background playback
        #if !targetEnvironment(simulator)
        Task {
            await AudioSessionManager.shared.configureSession()
        }
        #endif
    }
}

// MARK: - App State

@MainActor
class AppState: ObservableObject {
    @Published var selectedTab: Tab = .home
    @Published var showingImportSheet = false
    @Published var showingSettings = false
    @Published var colorScheme: ColorScheme = .light
    @Published var isFirstLaunch = true
    @Published var currentUser: User?
    
    enum Tab: String, CaseIterable {
        case home = "Home"
        case media = "Media"
        case conversations = "Conversations"
        case vocabulary = "Vocabulary"
        case profile = "Profile"
        
        var systemImage: String {
            switch self {
            case .home: return "house.fill"
            case .media: return "play.rectangle.fill"
            case .conversations: return "message.fill"
            case .vocabulary: return "book.fill"
            case .profile: return "person.fill"
            }
        }
    }
    
    func checkFirstLaunch() {
        isFirstLaunch = UserDefaults.standard.bool(forKey: "hasLaunchedBefore") == false
        if isFirstLaunch {
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
        }
    }
    
    func setColorScheme(_ scheme: ColorScheme) {
        colorScheme = scheme
        UserDefaults.standard.set(scheme == .dark, forKey: "prefersDarkMode")
    }
    
    func loadUserPreferences() {
        let prefersDark = UserDefaults.standard.bool(forKey: "prefersDarkMode")
        colorScheme = prefersDark ? .dark : .light
    }
}

// MARK: - Audio Session Manager

actor AudioSessionManager {
    static let shared = AudioSessionManager()
    
    private init() {}
    
    func configureSession() {
        #if !targetEnvironment(simulator)
        // Configure AVAudioSession for the app
        // This will be implemented when we add audio features
        #endif
    }
}