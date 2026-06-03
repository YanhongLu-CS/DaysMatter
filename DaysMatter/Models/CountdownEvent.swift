import Foundation

enum CountdownEventType: String, Codable, CaseIterable, Identifiable {
    case countdown
    case countUp

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .countdown:
            return "Countdown"
        case .countUp:
            return "Count-up"
        }
    }
}

struct CountdownEvent: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var targetDate: Date
    var type: CountdownEventType

    init(
        id: UUID = UUID(),
        title: String,
        targetDate: Date,
        type: CountdownEventType
    ) {
        self.id = id
        self.title = title
        self.targetDate = targetDate
        self.type = type
    }
}
