import SwiftUI

struct ContentView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            GroupBox("Audio Routing") {
                VStack(spacing: 10) {
                    Picker(
                        "Input",
                        selection: Binding(
                            get: { model.selectedInputDeviceID ?? "system-default" },
                            set: { model.updateInput(to: $0 == "system-default" ? nil : $0) }
                        )
                    ) {
                        Text("System Default").tag("system-default")
                        ForEach(model.inputDevices) { device in
                            Text(device.name).tag(device.id)
                        }
                    }

                    Picker(
                        "Output",
                        selection: Binding(
                            get: { model.selectedOutputDeviceID ?? "system-default" },
                            set: { model.updateOutput(to: $0 == "system-default" ? nil : $0) }
                        )
                    ) {
                        Text("System Default").tag("system-default")
                        ForEach(model.outputDevices) { device in
                            Text(device.name).tag(device.id)
                        }
                    }
                }
                .pickerStyle(.menu)
            }

            GroupBox("Timbre") {
                Picker(
                    "Voice",
                    selection: Binding(
                        get: { model.selectedTimbre },
                        set: { model.updateTimbre(to: $0) }
                    )
                ) {
                    ForEach(TimbrePreset.allCases) { timbre in
                        Text(timbre.displayName).tag(timbre)
                    }
                }
                .pickerStyle(.segmented)
            }

            HStack(spacing: 10) {
                Button {
                    model.togglePause()
                } label: {
                    Label(
                        model.isPaused ? "Resume" : "Pause",
                        systemImage: model.isPaused ? "play.fill" : "pause.fill")
                }

                Button {
                    model.toggleRecording()
                } label: {
                    Label(
                        model.isRecording ? "Stop Recording" : "Record",
                        systemImage: model.isRecording ? "stop.circle.fill" : "record.circle")
                }
                .tint(model.isRecording ? .red : .accentColor)
            }
            .buttonStyle(.borderedProminent)

            GroupBox("Saved Recordings") {
                if model.recordings.isEmpty {
                    Text("No recordings yet")
                        .foregroundStyle(.secondary)
                } else {
                    List(model.recordings, id: \.self) { recordingURL in
                        HStack {
                            Image(systemName: "waveform.path")
                            Text(recordingURL.lastPathComponent)
                            Spacer()
                            Text(recordingURL.path)
                                .lineLimit(1)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(minHeight: 120)
                }
            }

            if let errorMessage = model.errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.footnote)
            }
        }
        .padding(16)
        .frame(width: 640, height: 500)
    }
}
