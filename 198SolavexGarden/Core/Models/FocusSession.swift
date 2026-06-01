import Foundation

struct FocusSession: Identifiable, Codable, Equatable {
    let id: UUID
    let duration: Int
    let timestamp: Date
    let sessionType: SessionType
    var note: String

    init(
        id: UUID = UUID(),
        duration: Int,
        timestamp: Date = Date(),
        sessionType: SessionType,
        note: String = ""
    ) {
        self.id = id
        self.duration = duration
        self.timestamp = timestamp
        self.sessionType = sessionType
        self.note = note
    }

    enum CodingKeys: String, CodingKey {
        case id, duration, timestamp, sessionType, note
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        duration = try container.decode(Int.self, forKey: .duration)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        sessionType = try container.decode(SessionType.self, forKey: .sessionType)
        note = try container.decodeIfPresent(String.self, forKey: .note) ?? ""
    }
}

enum SessionType: String, Codable, CaseIterable, Identifiable {
    case work = "Work"
    case breakTime = "Break"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .work: return "Work"
        case .breakTime: return "Break"
        }
    }
}
