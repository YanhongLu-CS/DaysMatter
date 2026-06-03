import SwiftUI

struct EventListView: View {
    @ObservedObject var store: CountdownStore
    @State private var selectedEventID: CountdownEvent.ID?
    @State private var isShowingEditor = false
    @State private var editingEvent: CountdownEvent?

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedEventID) {
                ForEach(store.sortedEvents) { event in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                            .font(.body.weight(.medium))

                        Text("\(event.type.displayName) • \(event.targetDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .tag(event.id)
                    .contextMenu {
                        Button("Edit") {
                            edit(event)
                        }

                        Button("Delete", role: .destructive) {
                            store.delete(event)
                        }
                    }
                }
                .onDelete(perform: store.delete)
            }
            .navigationTitle("Events")
            .toolbar {
                ToolbarItem {
                    Button {
                        editingEvent = nil
                        isShowingEditor = true
                    } label: {
                        Label("Add Event", systemImage: "plus")
                    }
                }
            }
        } detail: {
            if let selectedEvent {
                detailView(for: selectedEvent)
            } else {
                EmptyEventDetailView()
            }
        }
        .sheet(isPresented: $isShowingEditor) {
            EditEventView(event: editingEvent) { event in
                if editingEvent == nil {
                    store.add(event)
                } else {
                    store.update(event)
                }
            }
        }
    }

    private var selectedEvent: CountdownEvent? {
        store.events.first { $0.id == selectedEventID }
    }

    private func detailView(for event: CountdownEvent) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(event.title)
                    .font(.largeTitle.weight(.semibold))

                Text(event.targetDate, format: .dateTime.year().month().day())
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            Text(store.shortDayText(for: event))
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .monospacedDigit()

            Text(store.detailText(for: event))
                .font(.headline)

            Spacer()

            HStack {
                Button {
                    edit(event)
                } label: {
                    Label("Edit", systemImage: "pencil")
                }

                Button(role: .destructive) {
                    store.delete(event)
                    selectedEventID = nil
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func edit(_ event: CountdownEvent) {
        editingEvent = event
        isShowingEditor = true
    }
}

private struct EmptyEventDetailView: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "calendar")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)

            Text("Select an Event")
                .font(.title3.weight(.semibold))

            Text("Choose an event from the list or add a new one.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
