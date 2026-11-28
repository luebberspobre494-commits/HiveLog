import SwiftUI
import SwiftData

struct HiveDetailView: View {
    let hive: Hive

    @Environment(\.modelContext) private var context

    @Query private var inspections: [Inspection]
    @Query private var treatments: [Treatment]

    @State private var showingInspection = false
    @State private var showingTreatment = false

    private var hiveInspections: [Inspection] {
        inspections.filter { $0.hiveID == hive.id }.sorted { $0.date > $1.date }
    }

    private var hiveTreatments: [Treatment] {
        treatments.filter { $0.hiveID == hive.id }.sorted { $0.startedOn > $1.startedOn }
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(hive.name).font(.title2.weight(.bold))
                    if !hive.site.isEmpty {
                        Text(hive.site).foregroundStyle(.secondary)
                    }
                    Text("Queen: \(String(hive.queenYear)) - \(hive.queenAgeNote)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            if let latest = hiveInspections.first {
                Section("Latest inspection") {
                    InspectionSummary(record: latest)
                }
            }

            Section {
                if hiveTreatments.isEmpty {
                    Text("No treatments logged.").foregroundStyle(.secondary)
                } else {
                    ForEach(hiveTreatments) { treatment in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(treatment.product).font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(treatment.isRunning ? "Running" : "Finished")
                                    .font(.caption)
                                    .foregroundStyle(treatment.isRunning ? .orange : .secondary)
                            }
                            Text(treatment.honeyStatus)
                                .font(.caption)
                                .foregroundStyle(treatment.daysUntilHoneySafe > 0 ? .orange : .green)
                        }
                    }
                    .onDelete(perform: deleteTreatments)
                }
            } header: {
                Text("Treatments")
            } footer: {
                Text("Honey supers stay off until the product's withdrawal period has passed.")
            }

            Section("History") {
                if hiveInspections.isEmpty {
                    Text("No inspections yet.").foregroundStyle(.secondary)
                } else {
                    ForEach(hiveInspections) { record in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(record.date, format: .dateTime.day().month().year())
                                    .font(.subheadline)
                                Text("\(record.broodFrames) brood - \(record.beeFrames) bee frames")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            MiteBadge(level: record.miteLevel, percent: record.varroaPercent)
                        }
                    }
                    .onDelete(perform: deleteInspections)
                }
            }
        }
        .navigationTitle(hive.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showingInspection = true
                    } label: {
                        Label("New inspection", systemImage: "list.clipboard")
                    }
                    Button {
                        showingTreatment = true
                    } label: {
                        Label("New treatment", systemImage: "cross.case")
                    }
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingInspection) {
            NewInspectionView(hive: hive)
        }
        .sheet(isPresented: $showingTreatment) {
            NewTreatmentView(hive: hive)
        }
    }

    private func deleteInspections(at offsets: IndexSet) {
        for index in offsets {
            context.delete(hiveInspections[index])
        }
        try? context.save()
    }

    private func deleteTreatments(at offsets: IndexSet) {
        for index in offsets {
            context.delete(hiveTreatments[index])
        }
        try? context.save()
    }
}

struct InspectionSummary: View {
    let record: Inspection

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(record.date, format: .dateTime.day().month().year())
                    .font(.subheadline.weight(.semibold))
                Spacer()
                MiteBadge(level: record.miteLevel, percent: record.varroaPercent)
            }

            HStack(spacing: 14) {
                flag("Queen seen", ok: record.queenSeen)
                flag("Eggs found", ok: record.eggsSeen)
            }

            Text("\(record.broodFrames) brood frames, \(record.beeFrames) frames of bees, \(String(format: "%.1f", record.storesFrames)) frames of stores")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Text(record.miteLevel.advice)
                .font(.footnote)
                .foregroundStyle(.secondary)

            if !record.notes.isEmpty {
                Text(record.notes)
                    .font(.footnote)
                    .italic()
            }
        }
        .padding(.vertical, 4)
    }

    private func flag(_ title: String, ok: Bool) -> some View {
        Label(title, systemImage: ok ? "checkmark.circle.fill" : "circle.dashed")
            .font(.caption)
            .foregroundStyle(ok ? .green : .secondary)
    }
}
