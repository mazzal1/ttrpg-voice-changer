import Foundation

public struct AudioDevice: Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let isSystemDefault: Bool

    public init(id: String, name: String, isSystemDefault: Bool = false) {
        self.id = id
        self.name = name
        self.isSystemDefault = isSystemDefault
    }
}

public enum TimbrePreset: String, CaseIterable, Identifiable, Sendable {
    case deepMonstrous
    case adultMale
    case adultFemale

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .deepMonstrous:
            return "Deep Monstrous"
        case .adultMale:
            return "Adult Male"
        case .adultFemale:
            return "Adult Female"
        }
    }

    public var processingProfile: TimbreProcessingProfile {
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

public struct TimbreProcessingProfile: Equatable, Sendable {
    public let pitch: Float
    public let rate: Float
    public let reverbBlend: Float
    public let distortionPreGain: Float

    public init(pitch: Float, rate: Float, reverbBlend: Float, distortionPreGain: Float) {
        self.pitch = pitch
        self.rate = rate
        self.reverbBlend = reverbBlend
        self.distortionPreGain = distortionPreGain
    }
}

public protocol AudioDeviceProviding {
    func inputDevices() throws -> [AudioDevice]
    func outputDevices() throws -> [AudioDevice]
}

public protocol LiveVoiceChanging {
    func configure(inputDeviceID: String?, outputDeviceID: String?) throws
    func startIfNeeded() throws
    func pause() throws
    func resume() throws
    func apply(timbre: TimbrePreset) throws
    func startRecording() throws -> URL
    func stopRecording() throws -> URL?
}

public final class VoiceChangerViewModel {
    public private(set) var inputDevices: [AudioDevice]
    public private(set) var outputDevices: [AudioDevice]
    public private(set) var selectedInputDeviceID: String?
    public private(set) var selectedOutputDeviceID: String?
    public private(set) var selectedTimbre: TimbrePreset
    public private(set) var isPaused: Bool
    public private(set) var isRecording: Bool
    public private(set) var recordings: [URL]

    private let deviceProvider: AudioDeviceProviding
    private let voiceChanger: LiveVoiceChanging

    public init(deviceProvider: AudioDeviceProviding, voiceChanger: LiveVoiceChanging) {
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

    public func load() throws {
        inputDevices = try deviceProvider.inputDevices()
        outputDevices = try deviceProvider.outputDevices()
        selectedInputDeviceID = inputDevices.first(where: \.isSystemDefault)?.id
        selectedOutputDeviceID = outputDevices.first(where: \.isSystemDefault)?.id

        try voiceChanger.configure(inputDeviceID: selectedInputDeviceID, outputDeviceID: selectedOutputDeviceID)
        try voiceChanger.apply(timbre: selectedTimbre)
        try voiceChanger.startIfNeeded()
    }

    public func selectInput(deviceID: String?) throws {
        selectedInputDeviceID = deviceID
        try voiceChanger.configure(inputDeviceID: selectedInputDeviceID, outputDeviceID: selectedOutputDeviceID)
    }

    public func selectOutput(deviceID: String?) throws {
        selectedOutputDeviceID = deviceID
        try voiceChanger.configure(inputDeviceID: selectedInputDeviceID, outputDeviceID: selectedOutputDeviceID)
    }

    public func select(timbre: TimbrePreset) throws {
        selectedTimbre = timbre
        try voiceChanger.apply(timbre: timbre)
    }

    public func togglePause() throws {
        if isPaused {
            try voiceChanger.resume()
        } else {
            try voiceChanger.pause()
        }
        isPaused.toggle()
    }

    public func toggleRecording() throws {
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
