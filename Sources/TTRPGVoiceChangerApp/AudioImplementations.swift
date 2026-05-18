#if os(macOS)
import AVFoundation
import AudioToolbox
import CoreAudio
import Foundation
import VoiceChangerCore

enum AudioRoutingError: LocalizedError {
    case cannotSetDevice(direction: String)
    case recordingAlreadyActive

    var errorDescription: String? {
        switch self {
        case .cannotSetDevice(let direction):
            return "Failed to select \(direction) audio device."
        case .recordingAlreadyActive:
            return "Recording is already active."
        }
    }
}

final class MacOSAudioDeviceProvider: AudioDeviceProviding {
    func inputDevices() throws -> [AudioDevice] {
        let defaultID = try defaultDeviceID(scope: kAudioHardwarePropertyDefaultInputDevice)
        return try devices(streamDirection: .input).map {
            AudioDevice(id: String($0.id), name: $0.name, isSystemDefault: $0.id == defaultID)
        }
    }

    func outputDevices() throws -> [AudioDevice] {
        let defaultID = try defaultDeviceID(scope: kAudioHardwarePropertyDefaultOutputDevice)
        return try devices(streamDirection: .output).map {
            AudioDevice(id: String($0.id), name: $0.name, isSystemDefault: $0.id == defaultID)
        }
    }

    private enum StreamDirection {
        case input
        case output
    }

    private func defaultDeviceID(scope: AudioObjectPropertySelector) throws -> AudioDeviceID {
        var deviceID = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: scope,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &propertyAddress, 0, nil, &size, &deviceID)
        guard status == noErr else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }
        return deviceID
    }

    private func devices(streamDirection: StreamDirection) throws -> [(id: AudioDeviceID, name: String)] {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var size: UInt32 = 0
        var status = AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &propertyAddress, 0, nil, &size)
        guard status == noErr else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }

        let deviceCount = Int(size) / MemoryLayout<AudioDeviceID>.size
        var deviceIDs = [AudioDeviceID](repeating: 0, count: deviceCount)

        status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &propertyAddress, 0, nil, &size, &deviceIDs)
        guard status == noErr else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }

        return try deviceIDs.compactMap { deviceID in
            guard try hasStreams(deviceID: deviceID, direction: streamDirection) else {
                return nil
            }
            return (deviceID, try name(for: deviceID))
        }
        .sorted(by: { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
    }

    private func hasStreams(deviceID: AudioDeviceID, direction: StreamDirection) throws -> Bool {
        let scope = direction == .input ? kAudioDevicePropertyScopeInput : kAudioDevicePropertyScopeOutput
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyStreams,
            mScope: scope,
            mElement: kAudioObjectPropertyElementMain
        )

        var size: UInt32 = 0
        let status = AudioObjectGetPropertyDataSize(deviceID, &propertyAddress, 0, nil, &size)
        guard status == noErr else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }
        return size > 0
    }

    private func name(for deviceID: AudioDeviceID) throws -> String {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioObjectPropertyName,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var name: CFString = "Unknown Device" as CFString
        var size = UInt32(MemoryLayout<CFString>.size)
        let status = AudioObjectGetPropertyData(deviceID, &propertyAddress, 0, nil, &size, &name)
        guard status == noErr else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }

        return name as String
    }
}

final class AVFoundationLiveVoiceChanger: LiveVoiceChanging {
    private let engine = AVAudioEngine()
    private let timePitch = AVAudioUnitTimePitch()
    private let varispeed = AVAudioUnitVarispeed()
    private let reverb = AVAudioUnitReverb()
    private let distortion = AVAudioUnitDistortion()
    private var currentRecordingURL: URL?
    private var recordingFile: AVAudioFile?

    init() {
        setupGraph()
    }

    func configure(inputDeviceID: String?, outputDeviceID: String?) throws {
        if let inputDeviceID,
           let parsedInput = UInt32(inputDeviceID),
           let audioUnit = engine.inputNode.audioUnit {
            try setAudioDevice(audioUnit: audioUnit, deviceID: parsedInput, scope: kAudioUnitScope_Global, bus: 1, direction: "input")
        }

        if let outputDeviceID,
           let parsedOutput = UInt32(outputDeviceID),
           let audioUnit = engine.outputNode.audioUnit {
            try setAudioDevice(audioUnit: audioUnit, deviceID: parsedOutput, scope: kAudioUnitScope_Global, bus: 0, direction: "output")
        }
    }

    func startIfNeeded() throws {
        if !engine.isRunning {
            try engine.start()
        }
    }

    func pause() throws {
        engine.pause()
    }

    func resume() throws {
        if !engine.isRunning {
            try engine.start()
        }
    }

    func apply(timbre: TimbrePreset) throws {
        let profile = timbre.processingProfile
        timePitch.pitch = profile.pitch
        varispeed.rate = profile.rate
        reverb.wetDryMix = profile.reverbBlend
        distortion.preGain = profile.distortionPreGain
    }

    func startRecording() throws -> URL {
        guard recordingFile == nil else {
            throw AudioRoutingError.recordingAlreadyActive
        }

        let folder = try recordingsDirectory()
        let fileURL = folder.appendingPathComponent("voice-changer-\(Int(Date().timeIntervalSince1970)).caf")
        let format = engine.mainMixerNode.outputFormat(forBus: 0)

        let file = try AVAudioFile(forWriting: fileURL, settings: format.settings)
        recordingFile = file
        currentRecordingURL = fileURL

        engine.mainMixerNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            try? self?.recordingFile?.write(from: buffer)
        }

        return fileURL
    }

    func stopRecording() throws -> URL? {
        engine.mainMixerNode.removeTap(onBus: 0)
        recordingFile = nil
        defer { currentRecordingURL = nil }
        return currentRecordingURL
    }

    private func setupGraph() {
        let input = engine.inputNode
        let main = engine.mainMixerNode

        engine.attach(timePitch)
        engine.attach(varispeed)
        engine.attach(reverb)
        engine.attach(distortion)

        reverb.loadFactoryPreset(.largeHall)
        distortion.loadFactoryPreset(.speechAlienChatter)

        let format = input.inputFormat(forBus: 0)
        engine.connect(input, to: timePitch, format: format)
        engine.connect(timePitch, to: varispeed, format: format)
        engine.connect(varispeed, to: reverb, format: format)
        engine.connect(reverb, to: distortion, format: format)
        engine.connect(distortion, to: main, format: format)

        try? apply(timbre: .deepMonstrous)
    }

    private func recordingsDirectory() throws -> URL {
        let baseURL = FileManager.default.urls(for: .musicDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser
        let outputURL = baseURL.appendingPathComponent("TTRPGVoiceChangerRecordings", isDirectory: true)
        try FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)
        return outputURL
    }

    private func setAudioDevice(audioUnit: AudioUnit, deviceID: AudioDeviceID, scope: AudioUnitScope, bus: UInt32, direction: String) throws {
        guard deviceID != 0 else { return }
        var mutableID = deviceID
        let status = AudioUnitSetProperty(audioUnit, kAudioOutputUnitProperty_CurrentDevice, scope, bus, &mutableID, UInt32(MemoryLayout<AudioDeviceID>.size))
        guard status == noErr else {
            throw AudioRoutingError.cannotSetDevice(direction: direction)
        }
    }
}

#else
import Foundation
import VoiceChangerCore

final class MacOSAudioDeviceProvider: AudioDeviceProviding {
    func inputDevices() throws -> [AudioDevice] { [] }
    func outputDevices() throws -> [AudioDevice] { [] }
}

final class AVFoundationLiveVoiceChanger: LiveVoiceChanging {
    func configure(inputDeviceID: String?, outputDeviceID: String?) throws {}
    func startIfNeeded() throws {}
    func pause() throws {}
    func resume() throws {}
    func apply(timbre: TimbrePreset) throws {}
    func startRecording() throws -> URL { URL(fileURLWithPath: "/tmp/recording.caf") }
    func stopRecording() throws -> URL? { nil }
}
#endif
