# Expanding the code base

## Architecture overview
All source code lives in the Xcode project at `RPGVoiceChanger/RPGVoiceChanger/`:
- `VoiceChangerModels.swift`: platform-agnostic domain models, timbre definitions, protocols, and view model logic.
- `AppModel.swift`: `@MainActor ObservableObject` wrapper that bridges the view model to SwiftUI.
- `AudioImplementations.swift`: macOS AVFoundation/CoreAudio implementation of `AudioDeviceProviding` and `LiveVoiceChanging`.
- `ContentView.swift`: main SwiftUI interface.
- `RPGVoiceChangerApp.swift`: app entry point.

## Recommended extension points
1. Add new timbres by extending `TimbrePreset` in `RPGVoiceChanger/RPGVoiceChanger/VoiceChangerModels.swift`.
2. Replace `AVFoundationLiveVoiceChanger` with a neural or external voice-conversion backend by conforming a new type to `LiveVoiceChanging`.
3. Add persistence for user settings by introducing a settings service and wiring it into `AppModel`.
4. Expand tests in `RPGVoiceChanger/RPGVoiceChangerTests/` for new core logic.

## Patterns to follow
- Keep business logic in `VoiceChangerModels.swift` and `AppModel.swift` so it remains easy to test.
- Keep macOS framework usage confined to `AudioImplementations.swift`.
- Use protocol-based dependency injection for services.
