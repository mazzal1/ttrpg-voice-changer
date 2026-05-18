//
//  RPGVoiceChangerApp.swift
//  RPGVoiceChanger
//
//  Created by Luca Mazzon on 18/05/26.
//

import SwiftUI

@main
struct RPGVoiceChangerApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
                .onAppear { model.load() }
        }
        .windowResizability(.contentSize)
    }
}
