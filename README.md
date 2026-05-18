# ttrpg-voice-changer

A macOS SwiftUI app for live voice-changing in tabletop RPG sessions.

![UI Preview](docs/ui-preview.png)

## Features
- Input/output device routing (defaults to system devices)
- Live timbre presets:
  - Deep Monstrous
  - Adult Male
  - Adult Female
- Pause / resume voice transformation
- Record processed audio and save recordings locally

## Installation
1. Use macOS 13+ with Xcode 15+.
2. Clone the repository:
   ```bash
   git clone https://github.com/mazzal1/ttrpg-voice-changer.git
   cd ttrpg-voice-changer
   ```
3. Open the folder as a Swift package in Xcode.
4. Select the `TTRPGVoiceChangerApp` executable target and run.

## Usage
1. Pick `System Default` or a specific input/output device.
2. Choose a timbre preset.
3. Use **Pause/Resume** to temporarily suspend processing.
4. Use **Record/Stop Recording** to capture processed voice.
5. Find generated recordings under `~/Music/TTRPGVoiceChangerRecordings`.

## Testing
Run core unit tests:
```bash
swift test
```

## Additional documentation
- [Expanding the code base](docs/EXPANDING_CODEBASE.md)
- [QA delivery test suite](docs/QA_DELIVERY_TEST_SUITE.md)
- [Developer completion steps](docs/DEVELOPER_COMPLETION_STEPS.md)
