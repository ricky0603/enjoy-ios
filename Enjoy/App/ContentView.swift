//
//  ContentView.swift
//  Enjoy
//
//  Created on 2024
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var showingOnboarding = false
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            ForEach(AppState.Tab.allCases, id: \.self) { tab in
                NavigationStack {
                    tabContent(for: tab)
                        .navigationTitle(tab.rawValue)
                        .toolbar {
                            toolbarContent(for: tab)
                        }
                }
                .tabItem {
                    Label(tab.rawValue, systemImage: tab.systemImage)
                }
                .tag(tab)
            }
        }
        .sheet(isPresented: $appState.showingImportSheet) {
            ImportMediaView()
        }
        .sheet(isPresented: $appState.showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showingOnboarding) {
            OnboardingView()
        }
        .onAppear {
            if appState.isFirstLaunch {
                showingOnboarding = true
            }
        }
    }
    
    @ViewBuilder
    private func tabContent(for tab: AppState.Tab) -> some View {
        switch tab {
        case .home:
            HomeView()
        case .media:
            MediaLibraryView()
        case .conversations:
            ConversationsView()
        case .vocabulary:
            VocabularyView()
        case .profile:
            ProfileView()
        }
    }
    
    @ToolbarContentBuilder
    private func toolbarContent(for tab: AppState.Tab) -> some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            switch tab {
            case .home:
                Button(action: { appState.showingImportSheet = true }) {
                    Image(systemName: "plus.circle.fill")
                }
            case .media:
                Button(action: { appState.showingImportSheet = true }) {
                    Image(systemName: "plus.circle.fill")
                }
            case .conversations:
                Button(action: { /* Start new conversation */ }) {
                    Image(systemName: "plus.bubble.fill")
                }
            case .vocabulary:
                Button(action: { /* Add new word */ }) {
                    Image(systemName: "plus.circle.fill")
                }
            case .profile:
                Button(action: { appState.showingSettings = true }) {
                    Image(systemName: "gearshape.fill")
                }
            }
        }
    }
}

// MARK: - Placeholder Views

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Audio.createdAt, order: .reverse) private var recentAudios: [Audio]
    @Query(sort: \Video.createdAt, order: .reverse) private var recentVideos: [Video]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Welcome Section
                WelcomeCard()
                
                // Quick Actions
                QuickActionsGrid()
                
                // Recent Media
                if !recentAudios.isEmpty || !recentVideos.isEmpty {
                    RecentMediaSection(audios: Array(recentAudios.prefix(5)), 
                                     videos: Array(recentVideos.prefix(5)))
                }
                
                // Learning Stats
                LearningStatsCard()
            }
            .padding()
        }
    }
}

struct WelcomeCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome to Enjoy")
                .font(.largeTitle.bold())
            Text("Start your language learning journey today")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.accentColor.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct QuickActionsGrid: View {
    let actions = [
        ("mic.fill", "Record", Color.red),
        ("play.fill", "Play Media", Color.blue),
        ("message.fill", "Chat", Color.green),
        ("book.fill", "Dictionary", Color.orange)
    ]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(actions, id: \.1) { icon, title, color in
                QuickActionButton(icon: icon, title: title, color: color)
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            Text(title)
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct RecentMediaSection: View {
    let audios: [Audio]
    let videos: [Video]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Media")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(audios) { audio in
                        MediaCard(title: audio.title, type: "audio")
                    }
                    ForEach(videos) { video in
                        MediaCard(title: video.title, type: "video")
                    }
                }
            }
        }
    }
}

struct MediaCard: View {
    let title: String
    let type: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: type == "audio" ? "music.note" : "play.rectangle.fill")
                .font(.largeTitle)
                .frame(width: 120, height: 80)
                .background(Color(.systemGray5))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            Text(title)
                .font(.caption)
                .lineLimit(2)
                .frame(width: 120, alignment: .leading)
        }
    }
}

struct LearningStatsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Progress")
                .font(.headline)
            
            HStack(spacing: 20) {
                StatItem(value: "15", label: "Minutes", icon: "clock.fill")
                StatItem(value: "3", label: "Sessions", icon: "play.circle.fill")
                StatItem(value: "25", label: "Words", icon: "text.book.closed.fill")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

struct StatItem: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
            Text(value)
                .font(.title2.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct MediaLibraryView: View {
    var body: some View {
        Text("Media Library")
            .font(.largeTitle)
    }
}

struct ConversationsView: View {
    var body: some View {
        Text("AI Conversations")
            .font(.largeTitle)
    }
}

struct VocabularyView: View {
    var body: some View {
        Text("Vocabulary")
            .font(.largeTitle)
    }
}

struct ProfileView: View {
    var body: some View {
        Text("Profile")
            .font(.largeTitle)
    }
}

struct ImportMediaView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Text("Import Media")
                .navigationTitle("Import")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Text("Settings")
                .navigationTitle("Settings")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}

struct OnboardingView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome to Enjoy")
                .font(.largeTitle.bold())
            
            Text("Learn languages through AI-powered conversations and media")
                .multilineTextAlignment(.center)
                .padding()
            
            Button("Get Started") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .modelContainer(for: [Audio.self, Video.self])
}