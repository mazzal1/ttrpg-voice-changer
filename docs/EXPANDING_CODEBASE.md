# Expanding the code base

## Architecture overview
- `Sources/VoiceChangerCore`: platform-agnostic domain models, timbre definitions, and view model logic.
- `Sources/TTRPGVoiceChangerApp`: macOS SwiftUI UI and AVFoundation/CoreAudio implementation.

## Recommended extension points
1. Add new timbres by extending `TimbrePreset` in `Sources/VoiceChangerCore/VoiceChangerModels.swift`.
2. Replace `AVFoundationLiveVoiceChanger` with a neural or external voice-conversion backend via `LiveVoiceChanging`.
3. Add persistence for user settings by introducing a settings service and wiring it into `AppModel`.
4. Expand tests in `Tests/VoiceChangerCoreTests` for new core logic.

## Patterns to follow
- Keep business logic in `VoiceChangerCore` so it remains easy to test.
- Keep macOS framework usage in app target files.
- Use protocol-based dependency injection for services.
