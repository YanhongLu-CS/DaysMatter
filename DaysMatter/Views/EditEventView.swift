import SwiftUI

struct EditEventView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var targetDate: Date
    @State private var type: CountdownEventType

    private let eventID: UUID
    private let onSave: (CountdownEvent) -> Void

    init(event: CountdownEvent?, onSave: @escaping (CountdownEvent) -> Void) {
        self.eventID = event?.id ?? UUID()
        self.onSave = onSave
        _title = State(initialValue: event?.title ?? "")
        _targetDate = State(initialValue: event?.targetDate ?? Date())
        _type = State(initialValue: event?.type ?? .countdown)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(eventTitle)
                .font(.title2.weight(.semibold))

            Form {
                TextField("Title", text: $title)

                DatePicker(
                    "Target Date",
                    selection: $targetDate,
                    displayedComponents: [.date]
                )

                Picker("Type", selection: $type) {
                    ForEach(CountdownEventType.allCases) { type in
                        Text(type.displayName).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }

            HStack {
                Spacer()

                Button("Cancel") {
                    dismiss()
                }

                Button("Save") {
                    save()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(24)
        .frame(width: 420)
    }

    private var eventTitle: String {
        title.isEmpty ? "Event" : title
    }

    private func save() {
        let event = CountdownEvent(
            id: eventID,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            targetDate: targetDate,
            type: type
        )

        onSave(event)
        dismiss()
    }
}
