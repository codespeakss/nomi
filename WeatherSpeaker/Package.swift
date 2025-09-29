// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "WeatherSpeaker",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(name: "WeatherSpeaker", targets: ["WeatherSpeaker"])
    ],
    targets: [
        .executableTarget(
            name: "WeatherSpeaker",
            path: "Sources/WeatherSpeaker"
        )
    ]
)
