# Enjoy iOS

An AI-powered language learning app for iOS, built with Swift and SwiftUI. This is the iOS version of the [Enjoy desktop application](https://github.com/enjoy-lab/enjoy).

## Features

### Core Learning Tools
- 🎧 **Audio/Video Learning**: Import and study from various media formats
- 🎙️ **Pronunciation Assessment**: Real-time speech evaluation using Azure Speech SDK
- 🤖 **AI Conversations**: Practice speaking with AI-powered chat partners
- 📖 **Smart Dictionary**: Integrated dictionary with instant word lookup
- 📝 **Note Taking**: Segment-based annotations for effective learning
- 📊 **Progress Tracking**: Monitor your learning journey with detailed analytics

### Content Sources
- YouTube videos and channels
- TED Talks
- Local media files
- Documents (EPUB, PDF, Markdown)

### AI Integration
- OpenAI GPT models for conversations and translations
- Azure Speech Services for pronunciation assessment
- On-device speech recognition

## Requirements

- iOS 18.0+
- iPadOS 18.0+ (for iPad)
- Xcode 16.0+
- Swift 6.0

## Architecture

### Technology Stack
- **UI Framework**: SwiftUI
- **Data Persistence**: SwiftData
- **Media Processing**: AVFoundation
- **Speech Recognition**: Speech Framework + Azure Speech SDK
- **Networking**: URLSession with async/await
- **AI Services**: OpenAI API, Azure Cognitive Services

### Project Structure
```
Enjoy/
├── App/                    # App lifecycle and configuration
├── Models/                 # SwiftData models
├── Views/                  # SwiftUI views
│   ├── Home/              # Dashboard and main navigation
│   ├── Media/             # Audio/video player and library
│   ├── Conversations/     # AI chat interface
│   ├── Recording/         # Voice recording and assessment
│   ├── Dictionary/        # Word lookup and vocabulary
│   └── Settings/          # App preferences
├── ViewModels/            # View models and business logic
├── Services/              # Service layer (AI, media, storage)
├── Resources/             # Assets and localization
└── Utilities/             # Helper functions and extensions
```

## Getting Started

### Prerequisites
1. Install Xcode 16 or later
2. Clone the repository:
```bash
git clone https://github.com/[your-username]/enjoy-ios.git
cd enjoy-ios
```

### Configuration
1. Open `Enjoy.xcodeproj` in Xcode
2. Configure your development team in project settings
3. Add your API keys in a `Config.xcconfig` file (see `Config.example.xcconfig`)

### API Keys Required
- OpenAI API key for AI conversations
- Azure Speech Services key for pronunciation assessment
- (Optional) YouTube Data API key for content access

### Build and Run
1. Select your target device or simulator
2. Press `Cmd+R` to build and run
3. For production builds, use the Release configuration

## Development

### SwiftData Models
The app uses SwiftData for local persistence. Core models include:
- `Audio`, `Video`: Media content
- `Recording`: User voice recordings
- `Transcription`: Speech-to-text results
- `Conversation`, `Message`: AI chat data
- `Note`, `Vocabulary`: Learning materials

### Dependency Management
Dependencies are managed via Swift Package Manager. Add new packages in Xcode:
1. File → Add Package Dependencies
2. Enter the package URL
3. Select version requirements

### Testing
```bash
# Run unit tests
xcodebuild test -scheme Enjoy -destination 'platform=iOS Simulator,name=iPhone 16'

# Run UI tests
xcodebuild test -scheme EnjoyUITests -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Features Roadmap

### Phase 1: Core Features (MVP)
- [x] Project setup and architecture
- [ ] Media playback (audio/video)
- [ ] Basic recording functionality
- [ ] OpenAI integration
- [ ] Local data persistence

### Phase 2: Advanced Features
- [ ] Pronunciation assessment
- [ ] YouTube content integration
- [ ] Dictionary system
- [ ] Progress tracking
- [ ] iPad optimization

### Phase 3: Platform Features
- [ ] iCloud sync
- [ ] Widgets and Live Activities
- [ ] Shortcuts integration
- [ ] Apple Watch companion app
- [ ] SharePlay for group study

## Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### Development Workflow
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style
- Follow Swift API Design Guidelines
- Use SwiftLint for code style enforcement
- Write unit tests for new features
- Update documentation as needed

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Original [Enjoy desktop application](https://github.com/enjoy-lab/enjoy) team
- OpenAI for GPT models
- Microsoft Azure for Speech Services
- The Swift and iOS development community

## Support

For issues and questions:
- Open an issue on GitHub
- Join our Discord community (coming soon)
- Check the [Wiki](https://github.com/[your-username]/enjoy-ios/wiki) for documentation

## Related Projects

- [Enjoy Desktop](https://github.com/enjoy-lab/enjoy) - Original Electron-based desktop application
- [Enjoy Web](https://github.com/enjoy-lab/enjoy-web) - Web version (if applicable)

---

Built with ❤️ for language learners everywhere