//
//  SystemStats.swift
//  SysMon
//
import Foundation
import Darwin

@MainActor
final class SystemStats : ObservableObject {
    private init() {}
    static let shared = SystemStats()

    @Published var cpuStats: String = "Unknown"
    @Published var memoryStats: String = "Unknown"

    func start() {
        Task.detached { [weak self] in
            guard let self else { return }
            while true {
                let cpu = self.fetchCPU()
                let mem = self.fetchMemory()
                Task { @MainActor in
                    self.cpuStats = cpu
                    self.memoryStats = mem
                }
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    nonisolated func fetchMemory() -> String {
        var info: task_vm_info_data_t = task_vm_info_data_t()
        var count: mach_msg_type_number_t = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        _ = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        let mb = Double(info.phys_footprint) / 1_048_576
        return String(format: "%.1f MB", mb)
    }

    nonisolated func fetchCPU() -> String {
        var info = host_cpu_load_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size)
        _ = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        let user   = Double(info.cpu_ticks.0)
        let system = Double(info.cpu_ticks.1)
        let idle   = Double(info.cpu_ticks.2)
        let nice   = Double(info.cpu_ticks.3)
        let total  = user + system + idle + nice
        guard total > 0 else { return "N/A" }
        let usage  = (user + system) / total * 100
        return String(format: "%.1f%%", usage)
    }
}