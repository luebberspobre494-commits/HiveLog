import SwiftUI
import SwiftData
import Charts

struct JournalView: View {
    @Query(sort: \Inspection.date, order: .reverse) private var inspections: [Inspection]
    @Query private var hives: [Hive]

    private var recent: [Inspection] {
        Array(inspections.prefix(20)).reversed()
    }

    var body: some View {
        NavigationStack {
            List {
                if inspections.count >= 2 {
                    Section("Varroa trend") {
                        Chart(recent) { record in
                            LineMark(
                                x: .value("Date", record.date),
                                y: .value("Mites %", record.varroaPercent)
                            )
                            .interpolationMethod(.catmullRom)
                            PointMark(
                                x: .value("Date", record.date),
                                y: .value("Mites %", record.varroaPercent)
                            )
                        }
                        .frame(height: 180)
                        .padding(.vertical, 8)
                        RuleMark(y: .value("Treat threshold", 6))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .foregroundStyle(.red.opacity(0.6))
                    }
                }

                if inspections.isEmpty {
                    Section {
                        ContentUnavailableView {
                            Label("Nothing logged", systemImage: "list.bullet.rectangle")
                        } description: {
                            Text("Inspections you save from a hive show up here, newest first.")
                        }
                    }
                } else {
                    Section("Inspections") {
                        ForEach(inspections) { record in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(hiveName(record.hiveID))
                                        .font(.subheadline.weight(.semibold))
                                    Spacer()
                                    Text(record.date, format: .dateTime.day().month().year())
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Text("\(record.broodFrames) brood / \(record.beeFrames) bees / \(String(format: "%.1f", record.storesFrames)) stores")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !record.notes.isEmpty {
                                    Text(record.notes).font(.caption).italic()
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("Journal")
        }
    }

    private func hiveName(_ id: UUID) -> String {
        hives.first { $0.id == id }?.name ?? "Deleted hive"
    }
}
