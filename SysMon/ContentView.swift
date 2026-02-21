//
//  ContentView.swift
//  SysMon
//
//  Created by 1234 on 21/02/2026.
//

import SwiftUI


struct ContentView: View {
    var body: some View {
        TabView {
            NetworkView().tabItem {
                Label("Network", systemImage: "wifi")
            }
            SystemView().tabItem {
                Label("System", systemImage: "cpu")
            }
            LogsView().tabItem {
                Label("Logs", systemImage: "list.bullet")
            }
        }
    }
}
struct NetworkView: View {
    @ObservedObject var network = NetworkMonitor.shared

    var body: some View {
        VStack(spacing: 16) {
            Text(network.isConnected ? "Connected" : "Disconnected")
                .font(.largeTitle)
                .foregroundColor(network.isConnected ? .green : .red)
            Text(network.connectionType)
                .font(.title2)
                .foregroundColor(.secondary)
        }
    }
}

struct SystemView: View {
    @ObservedObject var stats = SystemStats.shared

    var body: some View {
        VStack(spacing: 16) {
            Text("CPU: \(stats.cpuStats)")
                .font(.title2)
            Text("Memory: \(stats.memoryStats)")
                .font(.title2)
        }
    }
}

struct LogsView: View {
    @ObservedObject var logger = EventLogger.shared

    var body: some View {
        List(logger.events, id: \.time) { entry in
            VStack(alignment: .leading) {
                Text(entry.time.formatted(date: .omitted, time: .standard))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(entry.event)
                    .font(.body)
            }
        }
        .navigationTitle("Logs")
    }
}

#Preview {
    ContentView()
}
