import Foundation

enum PlanKind: String, Codable, CaseIterable, Identifiable {
    case daily
    case longTerm

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .daily:
            return "Daily"
        case .longTerm:
            return "Long-Term"
        }
    }
}

struct PlanItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var note: String
    var date: Date
    var kind: PlanKind
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        title: String,
        note: String = "",
        date: Date,
        kind: PlanKind,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.date = date
        self.kind = kind
        self.isCompleted = isCompleted
    }
}
