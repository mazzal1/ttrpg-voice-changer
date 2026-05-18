import Combine
import Foundation

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var inputDevices: [AudioDevice] = []
    @Published private(set) var outputDevices: [AudioDevice] = []
    @Published var selectedInputDeviceID: String?
    @Published var selectedOutputDeviceID: String?
    @Published var selectedTimbre: TimbrePreset = .deepMonstrous
    @Published private(set) var isPaused = false
    @Published private(set) var isRecording = false
    @Published private(set) var recordings: [URL] = []
    @Published private(set) var errorMessage: String?

    private let coreViewModel: VoiceChangerViewModel

    init(
        coreViewModel: VoiceChangerViewModel = VoiceChangerViewModel(
            deviceProvider: MacOSAudioDeviceProvider(), voiceChanger: AVFoundationLiveVoiceChanger()
        )
    ) {
        self.coreViewModel = coreViewModel
    }

    func load() {
        execute {
            do {
                try coreViewModel.load()
            } catch {
                // Log audio device loading errors but don't fail completely
                NSLog(
                    "[VoiceChanger] Warning: Audio device initialization had issues: %@",
                    error.localizedDescription)
            }
            syncFromCore()
        }
    }

    func updateInput(to id: String?) {
        execute {
            try coreViewModel.selectInput(deviceID: id)
            syncFromCore()
        }
    }

    func updateOutput(to id: String?) {
        execute {
            try coreViewModel.selectOutput(deviceID: id)
            syncFromCore()
        }
    }

    func updateTimbre(to timbre: TimbrePreset) {
        execute {
            try coreViewModel.select(timbre: timbre)
            syncFromCore()
        }
    }

    func togglePause() {
        execute {
            try coreViewModel.togglePause()
            syncFromCore()
        }
    }

    func toggleRecording() {
        execute {
            try coreViewModel.toggleRecording()
            syncFromCore()
        }
    }

    private func syncFromCore() {
        inputDevices = coreViewModel.inputDevices
        outputDevices = coreViewModel.outputDevices
        selectedInputDeviceID = coreViewModel.selectedInputDeviceID
        selectedOutputDeviceID = coreViewModel.selectedOutputDeviceID
        selectedTimbre = coreViewModel.selectedTimbre
        isPaused = coreViewModel.isPaused
        isRecording = coreViewModel.isRecording
        recordings = coreViewModel.recordings
        errorMessage = nil
    }

    private func execute(_ block: () throws -> Void) {
        do {
            try block()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
