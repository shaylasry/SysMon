//
//  SysMonApp.swift
//  SysMon
//
//  Created by 1234 on 21/02/2026.
//

import SwiftUI

@main
struct SysMonApp: App {
    init() {
        NetworkMonitor.shared.start()
        SystemStats.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
