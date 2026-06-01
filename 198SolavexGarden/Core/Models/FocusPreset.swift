import Foundation

struct FocusPreset: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var workDurationSec: Int
    var breakDurationSec: Int

    init(
        id: UUID = UUID(),
        name: String,
        workDurationSec: Int,
        breakDurationSec: Int
    ) {
        self.id = id
        self.name = name
        self.workDurationSec = workDurationSec
        self.breakDurationSec = breakDurationSec
    }

    static let defaults: [FocusPreset] = [
        FocusPreset(name: "Standard", workDurationSec: 1500, breakDurationSec: 300),
        FocusPreset(name: "Deep Work", workDurationSec: 5400, breakDurationSec: 600),
        FocusPreset(name: "Quick Focus", workDurationSec: 900, breakDurationSec: 180)
    ]
}
