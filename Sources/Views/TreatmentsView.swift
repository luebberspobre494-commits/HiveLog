import SwiftUI
import SwiftData

struct TreatmentsView: View {
    @Query(sort: \Treatment.startedOn, order: .reverse) private var treatments: [Treatment]
    @Query private var hives: [Hive]

    private var running: [Treatment] { treatments.filter(\.isRunning) }
    private var waiting: [Treatment] {
        treatments.filter { !$0.isRunning && $0.daysUntilHoneySafe > 0 }
    }
    private var finished: [Treatment] {
        treatments.filter { !$0.isRunning && $0.daysUntilHoneySafe <= 0 }
    }

    var body: some View {
        NavigationStack {
            Group {
                if treatments.isEmpty {
                    ContentUnavailableView {
                        Label("No treatments", systemImage: "cross.case")
                    } description: {
                        Text("Log a treatment to start the honey-withdrawal countdown.")
                    }
                } else {
                    List {
                        if !running.isEmpty {
                            Section("Running now") {
                                ForEach(running) { row($0) }
                            }
                        }
                        if !waiting.isEmpty {
                            Section("Supers still off") {
                                ForEach(waiting) { row($0) }
                            }
                        }
                        if !finished.isEmpty {
                            Section("Cleared") {
                                ForEach(finished) { row($0) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Treatments")
        }
    }

    private func row(_ treatment: Treatment) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(treatment.product).font(.subheadline.weight(.semibold))
                Spacer()
                Text(hiveName(treatment.hiveID))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(treatment.honeyStatus)
                .font(.caption)
                .foregroundStyle(treatment.daysUntilHoneySafe > 0 ? .orange : .green)
            Text("Started \(treatment.startedOn.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private func hiveName(_ id: UUID) -> String {
        hives.first { $0.id == id }?.name ?? "Unknown hive"
    }
}
