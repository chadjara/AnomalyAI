// swift-tools-version: 5.9
import PackageDescription

// Compile the same deterministic match logic independently of the iOS host.
let package = Package(name: "AnomalyAI", targets: [
    .target(name: "AnomalyAI", path: "Core"),
    .testTarget(name: "AnomalyAITests", dependencies: ["AnomalyAI"], path: "Tests")
])
