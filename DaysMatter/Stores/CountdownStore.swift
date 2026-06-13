import Foundation

@MainActor
final class CountdownStore: ObservableObject {
    @Published private(set) var events: [CountdownEvent] = [] {
        didSet {
            saveEvents()
        }
    }
    @Published private(set) var plans: [PlanItem] = [] {
        didSet {
            savePlans()
        }
    }
    @Published private var currentDate = Date()

    private let userDefaultsKey = "countdown.events.v1"
    private let plansUserDefaultsKey = "plans.items.v1"
    private let calendar = Calendar.current
    private var refreshTimer: Timer?

    init() {
        load()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.currentDate = Date()
            }
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }

    var sortedEvents: [CountdownEvent] {
        events.sorted { lhs, rhs in
            abs(dayValue(for: lhs)) < abs(dayValue(for: rhs))
        }
    }

    var nearestEvent: CountdownEvent? {
        sortedEvents.first
    }

    var todayPlans: [PlanItem] {
        sortedPlans(for: .daily).filter { calendar.isDateInToday($0.date) }
    }

    var upcomingLongTermPlans: [PlanItem] {
        sortedPlans(for: .longTerm).filter { !$0.isCompleted }.prefix(5).map { $0 }
    }

    var menuBarTitle: String {
        guard let event = nearestEvent else {
            return "D-Day"
        }

        return shortDayText(for: event)
    }

    func dayValue(for event: CountdownEvent) -> Int {
        let today = calendar.startOfDay(for: currentDate)
        let target = calendar.startOfDay(for: event.targetDate)
        let days = calendar.dateComponents([.day], from: today, to: target).day ?? 0

        switch event.type {
        case .countdown:
            return days
        case .countUp:
            return -days
        }
    }

    func shortDayText(for event: CountdownEvent) -> String {
        let days = dayValue(for: event)

        switch event.type {
        case .countdown:
            return days == 0 ? "D-Day" : "D-\(max(days, 0))"
        case .countUp:
            return days == 0 ? "D-Day" : "D+\(max(days, 0))"
        }
    }

    func detailText(for event: CountdownEvent) -> String {
        let days = dayValue(for: event)

        switch event.type {
        case .countdown:
            if days == 0 {
                return "Today"
            }
            if days < 0 {
                return "\(abs(days)) days ago"
            }
            return "\(days) days remaining"
        case .countUp:
            if days == 0 {
                return "Started today"
            }
            if days < 0 {
                return "Starts in \(abs(days)) days"
            }
            return "\(days) days elapsed"
        }
    }

    func add(_ event: CountdownEvent) {
        events.append(event)
    }

    func update(_ event: CountdownEvent) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else {
            return
        }

        events[index] = event
    }

    func delete(_ event: CountdownEvent) {
        events.removeAll { $0.id == event.id }
    }

    func delete(at offsets: IndexSet) {
        let sorted = sortedEvents
        let ids = offsets.map { sorted[$0].id }
        events.removeAll { ids.contains($0.id) }
    }

    func sortedPlans(for kind: PlanKind) -> [PlanItem] {
        plans
            .filter { $0.kind == kind }
            .sorted {
                if $0.isCompleted != $1.isCompleted {
                    return !$0.isCompleted
                }

                return $0.date < $1.date
            }
    }

    func add(_ plan: PlanItem) {
        plans.append(plan)
    }

    func update(_ plan: PlanItem) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else {
            return
        }

        plans[index] = plan
    }

    func toggleCompletion(for plan: PlanItem) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else {
            return
        }

        plans[index].isCompleted.toggle()
    }

    func delete(_ plan: PlanItem) {
        plans.removeAll { $0.id == plan.id }
    }

    func deletePlans(at offsets: IndexSet, kind: PlanKind) {
        let sorted = sortedPlans(for: kind)
        let ids = offsets.map { sorted[$0].id }
        plans.removeAll { ids.contains($0.id) }
    }

    private func load() {
        loadEvents()
        loadPlans()
    }

    private func loadEvents() {
        guard
            let data = UserDefaults.standard.data(forKey: userDefaultsKey),
            let decoded = try? JSONDecoder().decode([CountdownEvent].self, from: data)
        else {
            events = Self.sampleEvents
            return
        }

        events = decoded
    }

    private func loadPlans() {
        guard
            let data = UserDefaults.standard.data(forKey: plansUserDefaultsKey),
            let decoded = try? JSONDecoder().decode([PlanItem].self, from: data)
        else {
            plans = Self.samplePlans
            return
        }

        plans = decoded
    }

    private func saveEvents() {
        guard let encoded = try? JSONEncoder().encode(events) else {
            return
        }

        UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
    }

    private func savePlans() {
        guard let encoded = try? JSONEncoder().encode(plans) else {
            return
        }

        UserDefaults.standard.set(encoded, forKey: plansUserDefaultsKey)
    }

    private static var sampleEvents: [CountdownEvent] {
        [
            CountdownEvent(
                title: "Product Launch",
                targetDate: Calendar.current.date(byAdding: .day, value: 23, to: Date()) ?? Date(),
                type: .countdown
            ),
            CountdownEvent(
                title: "Started SwiftUI",
                targetDate: Calendar.current.date(byAdding: .day, value: -12, to: Date()) ?? Date(),
                type: .countUp
            )
        ]
    }

    private static var samplePlans: [PlanItem] {
        [
            PlanItem(
                title: "Review today's priorities",
                note: "Keep the list small and realistic.",
                date: Date(),
                kind: .daily
            ),
            PlanItem(
                title: "Ship the first menu bar app version",
                note: "Polish core flows before adding advanced reminders.",
                date: Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date(),
                kind: .longTerm
            )
        ]
    }
}
