import SwiftUI

struct PlanListView: View {
    @ObservedObject var store: CountdownStore
    let kind: PlanKind

    @State private var selectedPlanID: PlanItem.ID?
    @State private var isShowingEditor = false
    @State private var editingPlan: PlanItem?

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedPlanID) {
                ForEach(store.sortedPlans(for: kind)) { plan in
                    PlanRowView(plan: plan) {
                        store.toggleCompletion(for: plan)
                    }
                    .tag(plan.id)
                    .contextMenu {
                        Button("Edit") {
                            edit(plan)
                        }

                        Button("Delete", role: .destructive) {
                            store.delete(plan)
                        }
                    }
                }
                .onDelete { offsets in
                    store.deletePlans(at: offsets, kind: kind)
                }
            }
            .navigationTitle(kind == .daily ? "Daily Plan" : "Long-Term Plan")
            .toolbar {
                ToolbarItem {
                    Button {
                        editingPlan = nil
                        isShowingEditor = true
                    } label: {
                        Label("Add Plan", systemImage: "plus")
                    }
                }
            }
        } detail: {
            if let selectedPlan {
                detailView(for: selectedPlan)
            } else {
                EmptyPlanDetailView(kind: kind)
            }
        }
        .sheet(isPresented: $isShowingEditor) {
            EditPlanItemView(kind: kind, plan: editingPlan) { plan in
                if editingPlan == nil {
                    store.add(plan)
                } else {
                    store.update(plan)
                }
            }
        }
    }

    private var selectedPlan: PlanItem? {
        store.plans.first { $0.id == selectedPlanID }
    }

    private func detailView(for plan: PlanItem) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                Button {
                    store.toggleCompletion(for: plan)
                } label: {
                    Image(systemName: plan.isCompleted ? "checkmark.circle.fill" : "circle")
                }
                .buttonStyle(.plain)
                .font(.title2)

                VStack(alignment: .leading, spacing: 8) {
                    Text(plan.title)
                        .font(.largeTitle.weight(.semibold))
                        .strikethrough(plan.isCompleted)

                    Text(plan.date, format: .dateTime.year().month().day())
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }

            if !plan.note.isEmpty {
                Text(plan.note)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack {
                Button {
                    edit(plan)
                } label: {
                    Label("Edit", systemImage: "pencil")
                }

                Button(role: .destructive) {
                    store.delete(plan)
                    selectedPlanID = nil
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            .buttonStyle(.bordered)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func edit(_ plan: PlanItem) {
        editingPlan = plan
        isShowingEditor = true
    }
}

private struct PlanRowView: View {
    let plan: PlanItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onToggle) {
                Image(systemName: plan.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(plan.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(plan.title)
                    .font(.body.weight(.medium))
                    .strikethrough(plan.isCompleted)

                HStack(spacing: 6) {
                    Text(plan.date.formatted(date: .abbreviated, time: .omitted))

                    if !plan.note.isEmpty {
                        Text("•")
                        Text(plan.note)
                            .lineLimit(1)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }
}

private struct EmptyPlanDetailView: View {
    let kind: PlanKind

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: kind == .daily ? "checklist" : "map")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)

            Text(kind == .daily ? "Select a Daily Plan" : "Select a Long-Term Plan")
                .font(.title3.weight(.semibold))

            Text("Choose a plan from the list or add a new one.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
