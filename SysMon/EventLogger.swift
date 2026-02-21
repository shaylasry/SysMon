
import Foundation

struct LogEntry: Encodable {
    let time: Date
    let event: String
}

@MainActor
final class EventLogger: ObservableObject {
    static let shared = EventLogger()
    private init() {}

    @Published private(set) var events: [LogEntry] = []

    func log(_ message: String) {
        let entry = LogEntry(time: Date(), event: message)
        events.append(entry)
        print("\(entry.time.formatted(date: .omitted, time: .standard)) \(message)")
    }

    func exportJSON() async -> String {
        let snapshot = events
        return await Task.detached(priority: .userInitiated) {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = .prettyPrinted
            guard let data = try? encoder.encode(snapshot) else { return "" }
            return String(data: data, encoding: .utf8) ?? ""
        }.value
    }
}
