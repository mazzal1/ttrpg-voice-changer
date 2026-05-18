# ttrpg-voice-changer

A macOS SwiftUI app for live voice-changing in tabletop RPG sessions.

## Features
- Input/output device routing (defaults to system devices)
- Live timbre presets:
  - Deep Monstrous
  - Adult Male
  - Adult Female
- Pause / resume voice transformation
- Record processed audio and save recordings locally

## Requirements
- macOS 13+
- Xcode 26+

## Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/mazzal1/ttrpg-voice-changer.git
   ```
2. Open `RPGVoiceChanger/RPGVoiceChanger.xcodeproj` in Xcode.
3. Select the `RPGVoiceChanger` scheme and a macOS destination, then run.

## Usage
1. Pick `System Default` or a specific input/output device.
2. Choose a timbre preset.
3. Use **Pause/Resume** to temporarily suspend processing.
4. Use **Record/Stop Recording** to capture processed voice.
5. Find generated recordings under `~/Music/TTRPGVoiceChangerRecordings`.

## Testing
Run unit tests from Xcode with **⌘U**, or from the terminal:
```bash
xcodebuild test -project RPGVoiceChanger/RPGVoiceChanger.xcodeproj -scheme RPGVoiceChanger -destination 'platform=macOS'
```

## Additional documentation
- [Expanding the code base](docs/EXPANDING_CODEBASE.md)
- [QA delivery test suite](docs/QA_DELIVERY_TEST_SUITE.md)
- [Developer completion steps](docs/DEVELOPER_COMPLETION_STEPS.md)
- [Runtime fixes](docs/RUNTIME_FIXES.md)
