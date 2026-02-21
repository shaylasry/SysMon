//
//  NetworkMonitor.swift
//  SysMon
//

import Foundation
import Network

@MainActor
final class NetworkMonitor: ObservableObject {
    private init() {}
    static let shared = NetworkMonitor()
    
    private let queue = DispatchQueue(label: "NetworkMonitor.queue")
    private let monitor = NWPathMonitor()

    @Published var isConnected: Bool = false
    @Published var connectionType: String = "Unknown"

    func start() {
        monitor.pathUpdateHandler = { path in
            let connected = path.status == .satisfied
            let type: String
            switch true {
            case path.usesInterfaceType(.wifi): type = "WiFi"
            case path.usesInterfaceType(.cellular): type = "Cellular"
            case path.usesInterfaceType(.wiredEthernet): type = "Ethernet"
            default: type = "Unknown"
            }             

            Task { @MainActor in 
                self.isConnected = connected
                self.connectionType = type
                let connectionStatus = connected ? "Connected" : "Disconnected"
                EventLogger.shared.log("[NETWORK] Status: \(connectionStatus) | Interface \(type)")
            }
        }

        monitor.start(queue: queue)

    }

    func stop() { monitor.cancel() }

}
