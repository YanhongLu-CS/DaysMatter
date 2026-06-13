import SwiftUI

struct MenuBarView: View {
    @ObservedObject var store: CountdownStore
    @Environment(\.openWindow) private var openWindow
    @State private var selectedPlanID: PlanItem.ID?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if store.sortedEvents.isEmpty {
                EmptyStateView(
                    title: "No Events",
                    systemImage: "calendar.badge.plus",
                    message: "Add your first countdown or count-up event."
                )
                .frame(height: 140)
            } else {
                VStack(spacing: 0) {
                    ForEach(store.sortedEvents.prefix(8)) { event in
                        eventRow(event)

                        if event.id != store.sortedEvents.prefix(8).last?.id {
                            Divider()
                        }
                    }
                }
            }

            planSection
            selectedPlanDetail

            HStack {
                Button {
                    openEventsWindow()
                } label: {
                    Label("Edit Events", systemImage: "pencil")
                }

                Spacer()

                Button {
                    NSApp.terminate(nil)
                } label: {
                    Label("Quit", systemImage: "power")
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(14)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Days Matter")
                    .font(.headline)

                Text(store.nearestEvent?.title ?? "No upcoming events")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(store.menuBarTitle)
                .font(.title3.monospacedDigit().weight(.semibold))
        }
    }

    private func eventRow(_ event: CountdownEvent) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(event.title)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                Text(event.targetDate, format: .dateTime.year().month().day())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text(store.shortDayText(for: event))
                    .font(.headline.monospacedDigit())

                Text(store.detailText(for: event))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 9)
    }

    private var planSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()

            HStack {
                Label("Today", systemImage: "checklist")
                    .font(.caption.weight(.semibold))

                Spacer()

                Text("\(store.todayPlans.filter { !$0.isCompleted }.count) open")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if store.todayPlans.isEmpty {
                Text("No daily plans for today")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(store.todayPlans.prefix(3)) { plan in
                    planRow(plan)
                }
            }

            HStack {
                Label("Long-Term", systemImage: "map")
                    .font(.caption.weight(.semibold))

                Spacer()
            }

            if store.upcomingLongTermPlans.isEmpty {
                Text("No open long-term plans")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(store.upcomingLongTermPlans.prefix(2)) { plan in
                    planRow(plan)
                }
            }
        }
    }

    private func planRow(_ plan: PlanItem) -> some View {
        HStack(spacing: 8) {
            Button {
                store.toggleCompletion(for: plan)
            } label: {
                Image(systemName: plan.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(plan.isCompleted ? .green : .secondary)
                    .frame(width: 16, height: 16)
            }
            .buttonStyle(.plain)
            .help(plan.isCompleted ? "Mark as open" : "Mark as complete")

            Button {
                selectedPlanID = selectedPlanID == plan.id ? nil : plan.id
            } label: {
                Text(plan.title)
                    .font(.caption)
                    .foregroundStyle(.primary)
                    .strikethrough(plan.isCompleted)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            Spacer()

            Text(plan.date, format: .dateTime.month().day())
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private var selectedPlanDetail: some View {
        if let selectedPlan {
            VStack(alignment: .leading, spacing: 6) {
                Divider()

                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedPlan.title)
                            .font(.caption.weight(.semibold))
                            .lineLimit(2)

                        Text(selectedPlan.date, format: .dateTime.year().month().day())
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(selectedPlan.isCompleted ? "Done" : "Open")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(selectedPlan.isCompleted ? .green : .secondary)
                }

                if selectedPlan.note.isEmpty {
                    Text("No details")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text(selectedPlan.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(8)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var selectedPlan: PlanItem? {
        guard let selectedPlanID else {
            return nil
        }

        return store.plans.first { $0.id == selectedPlanID }
    }

    private func openEventsWindow() {
        openWindow(id: "events")
        NSApp.activate(ignoringOtherApps: true)
    }
}

private struct EmptyStateView: View {
    let title: String
    let systemImage: String
    let message: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.title)
                .foregroundStyle(.secondary)

            Text(title)
                .font(.headline)

            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
