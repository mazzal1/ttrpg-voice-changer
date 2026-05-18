import SwiftUI

@main
struct TTRPGVoiceChangerApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
                .onAppear {
                    model.load()
                }
        }
        .windowResizability(.contentSize)
    }
}
