import Foundation

struct AudioDevice: Equatable, Identifiable, Sendable {
    let id: String
    let name: String
    let isSystemDefault: Bool

    init(id: String, name: String, isSystemDefault: Bool = false) {
        self.id = id
        self.name = name
        self.isSystemDefault = isSystemDefault
    }
}

enum TimbrePreset: String, CaseIterable, Identifiable, Sendable {
    case deepMonstrous
    case adultMale
    case adultFemale

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .deepMonstrous:
            return "Deep Monstrous"
        case .adultMale:
            return "Adult Male"
        case .adultFemale:
            return "Adult Female"
        }
    }

    var processingProfile: TimbreProcessingProfile {
        switch self {
        case .deepMonstrous:
            return .init(pitch: -420, rate: 0.87, reverbBlend: 18, distortionPreGain: -8)
        case .adultMale:
            return .init(pitch: -120, rate: 0.95, reverbBlend: 9, distortionPreGain: -2)
        case .adultFemale:
            return .init(pitch: 240, rate: 1.04, reverbBlend: 11, distortionPreGain: -3)
        }
    }
}

struct TimbreProcessingProfile: Equatable, Sendable {
    let pitch: Float
    let rate: Float
    let reverbBlend: Float
    let distortionPreGain: Float

    init(pitch: Float, rate: Float, reverbBlend: Float, distortionPreGain: Float) {
        self.pitch = pitch
        self.rate = rate
        self.reverbBlend = reverbBlend
        self.distortionPreGain = distortionPreGain
    }
}

protocol AudioDeviceProviding {
    func inputDevices() throws -> [AudioDevice]
    func outputDevices() throws -> [AudioDevice]
}

protocol LiveVoiceChanging {
    func configure(inputDeviceID: String?, outputDeviceID: String?) throws
    func startIfNeeded() throws
    func pause() throws
    func resume() throws
    func apply(timbre: TimbrePreset) throws
    func startRecording() throws -> URL
    func stopRecording() throws -> URL?
}

final class VoiceChangerViewModel {
    private(set) var inputDevices: [AudioDevice]
    private(set) var outputDevices: [AudioDevice]
    private(set) var selectedInputDeviceID: String?
    private(set) var selectedOutputDeviceID: String?
    private(set) var selectedTimbre: TimbrePreset
    private(set) var isPaused: Bool
    private(set) var isRecording: Bool
    private(set) var recordings: [URL]

    private let deviceProvider: AudioDeviceProviding
    private let voiceChanger: LiveVoiceChanging

    init(deviceProvider: AudioDeviceProviding, voiceChanger: LiveVoiceChanging) {
        self.deviceProvider = deviceProvider
        self.voiceChanger = voiceChanger
        self.inputDevices = []
        self.outputDevices = []
        self.selectedInputDeviceID = nil
        self.selectedOutputDeviceID = nil
        self.selectedTimbre = .deepMonstrous
        self.isPaused = false
        self.isRecording = false
        self.recordings = []
    }

    func load() throws {
        inputDevices = try deviceProvider.inputDevices()
        outputDevices = try deviceProvider.outputDevices()
        selectedInputDeviceID = inputDevices.first(where: \.isSystemDefault)?.id
        selectedOutputDeviceID = outputDevices.first(where: \.isSystemDefault)?.id

        try voiceChanger.configure(
            inputDeviceID: selectedInputDeviceID, outputDeviceID: selectedOutputDeviceID)
        try voiceChanger.apply(timbre: selectedTimbre)
        try voiceChanger.startIfNeeded()
    }

    func selectInput(deviceID: String?) throws {
        selectedInputDeviceID = deviceID
        try voiceChanger.configure(
            inputDeviceID: selectedInputDeviceID, outputDeviceID: selectedOutputDeviceID)
    }

    func selectOutput(deviceID: String?) throws {
        selectedOutputDeviceID = deviceID
        try voiceChanger.configure(
            inputDeviceID: selectedInputDeviceID, outputDeviceID: selectedOutputDeviceID)
    }

    func select(timbre: TimbrePreset) throws {
        selectedTimbre = timbre
        try voiceChanger.apply(timbre: timbre)
    }

    func togglePause() throws {
        if isPaused {
            try voiceChanger.resume()
        } else {
            try voiceChanger.pause()
        }
        isPaused.toggle()
    }

    func toggleRecording() throws {
        if isRecording {
            if let url = try voiceChanger.stopRecording() {
                recordings.insert(url, at: 0)
            }
        } else {
            _ = try voiceChanger.startRecording()
        }
        isRecording.toggle()
    }
}
