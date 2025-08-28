// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "EnjoyDependencies",
    platforms: [
        .iOS(.v18),
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "EnjoyDependencies",
            targets: ["EnjoyDependencies"]
        ),
    ],
    dependencies: [
        // OpenAI API Client
        .package(url: "https://github.com/MacPaw/OpenAI.git", from: "0.3.0"),
        
        // HTML Parsing for content extraction
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.7.0"),
        
        // Markdown rendering
        .package(url: "https://github.com/gonzalezreal/swift-markdown-ui.git", from: "2.4.0"),
        
        // Async Algorithms for streaming
        .package(url: "https://github.com/apple/swift-async-algorithms.git", from: "1.0.0"),
        
        // KeychainAccess for secure storage
        .package(url: "https://github.com/kishikawakatsumi/KeychainAccess.git", from: "4.2.2"),
        
        // Alamofire for advanced networking (optional, for complex cases)
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.9.0"),
        
        // SwiftLint for code quality (development only)
        .package(url: "https://github.com/realm/SwiftLint.git", from: "0.57.0"),
    ],
    targets: [
        .target(
            name: "EnjoyDependencies",
            dependencies: [
                .product(name: "OpenAI", package: "OpenAI"),
                .product(name: "SwiftSoup", package: "SwiftSoup"),
                .product(name: "MarkdownUI", package: "swift-markdown-ui"),
                .product(name: "AsyncAlgorithms", package: "swift-async-algorithms"),
                .product(name: "KeychainAccess", package: "KeychainAccess"),
                .product(name: "Alamofire", package: "Alamofire"),
            ]
        ),
    ]
)