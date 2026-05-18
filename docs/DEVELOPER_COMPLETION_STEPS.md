# Developer completion steps

After cloning and before shipping:

1. Open the package in Xcode on macOS 13+.
2. Grant microphone permission when prompted.
3. Replace the generated placeholder icon set (`AppIcon.csv` source + `AppIcon-512.png` / `AppIcon-1024.png`) in `Sources/TTRPGVoiceChangerApp/Resources/Assets.xcassets/AppIcon.appiconset/` with production image assets from your design pipeline.
4. Sign the app with a valid Apple Developer Team in Xcode Signing & Capabilities.
5. Archive and notarize the app if distributing outside the App Store.
