//
//  RPGVoiceChangerTests.swift
//  RPGVoiceChangerTests
//
//  Created by Luca Mazzon on 18/05/26.
//

import XCTest

@testable import RPGVoiceChanger

final class VoiceChangerViewModelTests: XCTestCase {
    func testLoadDefaultsToSystemDevicesAndStartsEngine() throws {
        let provider = MockDeviceProvider(
            input: [.init(id: "in-default", name: "Built-In Mic", isSystemDefault: true)],
            output: [.init(id: "out-default", name: "Built-In Speakers", isSystemDefault: true)]
        )
        let changer = MockVoiceChanger()
        let viewModel = VoiceChangerViewModel(deviceProvider: provider, voiceChanger: changer)

        try viewModel.load()

        XCTAssertEqual(viewModel.selectedInputDeviceID, "in-default")
        XCTAssertEqual(viewModel.selectedOutputDeviceID, "out-default")
        XCTAssertEqual(changer.startCalls, 1)
        XCTAssertEqual(changer.lastAppliedTimbre, .deepMonstrous)
    }

    func testPauseAndResumeToggleState() throws {
        let viewModel = VoiceChangerViewModel(
            deviceProvider: MockDeviceProvider(input: [], output: []),
            voiceChanger: MockVoiceChanger()
        )

        try viewModel.togglePause()
        XCTAssertTrue(viewModel.isPaused)

        try viewModel.togglePause()
        XCTAssertFalse(viewModel.isPaused)
    }

    func testRecordingLifecycleSavesReturnedURL() throws {
        let changer = MockVoiceChanger(recordingURL: URL(fileURLWithPath: "/tmp/voice.caf"))
        let viewModel = VoiceChangerViewModel(
            deviceProvider: MockDeviceProvider(input: [], output: []),
            voiceChanger: changer
        )

        try viewModel.toggleRecording()
        XCTAssertTrue(viewModel.isRecording)

        try viewModel.toggleRecording()
        XCTAssertFalse(viewModel.isRecording)
        XCTAssertEqual(viewModel.recordings.first?.lastPathComponent, "voice.caf")
    }
}

private struct MockDeviceProvider: AudioDeviceProviding {
    let input: [AudioDevice]
    let output: [AudioDevice]

    func inputDevices() throws -> [AudioDevice] { input }
    func outputDevices() throws -> [AudioDevice] { output }
}

private final class MockVoiceChanger: LiveVoiceChanging {
    private(set) var startCalls = 0
    private(set) var lastAppliedTimbre: TimbrePreset?
    private let recordingURL: URL

    init(recordingURL: URL = URL(fileURLWithPath: "/tmp/fallback.caf")) {
        self.recordingURL = recordingURL
    }

    func configure(inputDeviceID: String?, outputDeviceID: String?) throws {}

    func startIfNeeded() throws {
        startCalls += 1
    }

    func pause() throws {}

    func resume() throws {}

    func apply(timbre: TimbrePreset) throws {
        lastAppliedTimbre = timbre
    }

    func startRecording() throws -> URL {
        recordingURL
    }

    func stopRecording() throws -> URL? {
        recordingURL
    }
}
