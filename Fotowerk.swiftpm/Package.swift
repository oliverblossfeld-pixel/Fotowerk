// swift-tools-version: 5.9

// App-Paket für Swift Playgrounds (iPad) und Xcode.
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Fotowerk",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "Fotowerk",
            targets: ["AppModule"],
            bundleIdentifier: "de.fotowerk.editor",
            teamIdentifier: "",
            displayVersion: "0.1",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .camera),
            accentColor: .presetColor(.teal),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ],
            capabilities: [
                .photoLibraryAdd(purposeString: "Fotowerk sichert bearbeitete Bilder in deiner Fotomediathek.")
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
