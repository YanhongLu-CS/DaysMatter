import SwiftUI

struct EditPlanItemView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var note: String
    @State private var date: Date
    @State private var isCompleted: Bool

    private let planID: UUID
    private let kind: PlanKind
    private let onSave: (PlanItem) -> Void

    init(kind: PlanKind, plan: PlanItem?, onSave: @escaping (PlanItem) -> Void) {
        self.kind = kind
        self.planID = plan?.id ?? UUID()
        self.onSave = onSave
        _title = State(initialValue: plan?.title ?? "")
        _note = State(initialValue: plan?.note ?? "")
        _date = State(initialValue: plan?.date ?? Date())
        _isCompleted = State(initialValue: plan?.isCompleted ?? false)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(kind == .daily ? "Daily Plan" : "Long-Term Plan")
                .font(.title2.weight(.semibold))

            Form {
                TextField("Title", text: $title)

                DatePicker(
                    kind == .daily ? "Plan Date" : "Target Date",
                    selection: $date,
                    displayedComponents: [.date]
                )

                TextField("Note", text: $note, axis: .vertical)
                    .lineLimit(3...5)

                Toggle("Completed", isOn: $isCompleted)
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
        .frame(width: 440)
    }

    private func save() {
        let plan = PlanItem(
            id: planID,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            date: date,
            kind: kind,
            isCompleted: isCompleted
        )

        onSave(plan)
        dismiss()
    }
}
