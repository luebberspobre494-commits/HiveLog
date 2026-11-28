import SwiftUI
import SwiftData

struct HivesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Hive.name) private var hives: [Hive]
    @Query private var inspections: [Inspection]
    @Query private var treatments: [Treatment]

    @State private var showingNewHive = false

    var body: some View {
        NavigationStack {
            Group {
                if hives.isEmpty {
                    ContentUnavailableView {
                        Label("No hives yet", systemImage: "square.grid.2x2")
                    } description: {
                        Text("Add the hives you keep. Every inspection, mite count and treatment stays on this phone.")
                    } actions: {
                        Button("Add a hive") { showingNewHive = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(hives) { hive in
                            NavigationLink {
                                HiveDetailView(hive: hive)
                            } label: {
                                HiveRow(
                                    hive: hive,
                                    lastInspection: Apiary.lastInspection(for: hive, in: inspections),
                                    hasRunningTreatment: treatments.contains {
                                        $0.hiveID == hive.id && $0.isRunning
                                    }
                                )
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Hives")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewHive = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewHive) {
                NewHiveView()
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let hive = hives[index]
            for item in inspections where item.hiveID == hive.id {
                context.delete(item)
            }
            for item in treatments where item.hiveID == hive.id {
                context.delete(item)
            }
            context.delete(hive)
        }
        try? context.save()
    }
}

struct HiveRow: View {
    let hive: Hive
    let lastInspection: Inspection?
    let hasRunningTreatment: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(hive.name).font(.headline)
                if hasRunningTreatment {
                    Image(systemName: "cross.case.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                Spacer()
                if let lastInspection {
                    MiteBadge(level: lastInspection.miteLevel, percent: lastInspection.varroaPercent)
                }
            }

            if !hive.site.isEmpty {
                Text(hive.site).font(.subheadline).foregroundStyle(.secondary)
            }

            Text(statusLine)
                .font(.caption)
                .foregroundStyle(isOverdue ? .orange : .secondary)
        }
        .padding(.vertical, 4)
    }

    private var isOverdue: Bool {
        guard let lastInspection else { return true }
        return Apiary.days(since: lastInspection.date) > Apiary.inspectionIntervalDays
    }

    private var statusLine: String {
        guard let lastInspection else { return "Never inspected" }
        let days = Apiary.days(since: lastInspection.date)
        if days == 0 { return "Inspected today" }
        if isOverdue { return "Last inspected \(days) days ago - due now" }
        return "Last inspected \(days) day\(days == 1 ? "" : "s") ago"
    }
}

struct MiteBadge: View {
    let level: MiteLevel
    let percent: Double

    var body: some View {
        Text(String(format: "%.1f%%", percent))
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }

    private var color: Color {
        switch level {
        case .clear: return .green
        case .watch: return .orange
        case .treat: return .red
        }
    }
}
