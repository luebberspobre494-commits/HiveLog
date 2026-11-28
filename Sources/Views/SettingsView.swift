import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query private var hives: [Hive]
    @Query private var inspections: [Inspection]
    @Query private var treatments: [Treatment]

    @State private var exportURL: URL?

    var body: some View {
        NavigationStack {
            List {
                Section("Data") {
                    LabeledContent("Hives", value: "\(hives.count)")
                    LabeledContent("Inspections", value: "\(inspections.count)")
                    LabeledContent("Treatments", value: "\(treatments.count)")

                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label("Share CSV", systemImage: "square.and.arrow.up")
                        }
                    } else {
                        Button {
                            writeCSV()
                        } label: {
                            Label("Export CSV", systemImage: "tablecells")
                        }
                    }
                }

                Section {
                    Text("HiveLog runs entirely on this device. There is no account, no server and no analytics. Deleting the app deletes the records.")
                        .font(.footnote)
                } header: {
                    Text("Privacy")
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    Link("Support", destination: URL(string: "https://luebberspobre494-commits.github.io/HiveLog/support.html")!)
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func writeCSV() {
        var lines = ["hive,date,broodFrames,beeFrames,storesFrames,mites,beeSample,percent,notes"]
        let formatter = ISO8601DateFormatter()
        for record in inspections {
            let name = hives.first { $0.id == record.hiveID }?.name ?? ""
            let note = record.notes.replacingOccurrences(of: ",", with: ";")
            lines.append([
                name,
                formatter.string(from: record.date),
                String(record.broodFrames),
                String(record.beeFrames),
                String(format: "%.1f", record.storesFrames),
                String(record.varroaCount),
                String(record.beeSample),
                String(format: "%.2f", record.varroaPercent),
                note
            ].joined(separator: ","))
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("HiveLog.csv")
        do {
            try lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
            exportURL = url
        } catch {
            exportURL = nil
        }
    }
}
