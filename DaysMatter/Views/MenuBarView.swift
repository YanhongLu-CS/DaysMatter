import SwiftUI

struct MenuBarView: View {
    @ObservedObject var store: CountdownStore
    @Environment(\.openWindow) private var openWindow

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
