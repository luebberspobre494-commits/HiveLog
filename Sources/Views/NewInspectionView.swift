import SwiftUI
import SwiftData

struct NewInspectionView: View {
    let hive: Hive

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var date = Date.now
    @State private var queenSeen = false
    @State private var eggsSeen = false
    @State private var broodFrames = 4
    @State private var beeFrames = 8
    @State private var storesFrames = 3.0
    @State private var temperament = 3
    @State private var varroaCount = 0
    @State private var beeSample = 300
    @State private var notes = ""

    private var percent: Double {
        guard beeSample > 0 else { return 0 }
        return Double(varroaCount) / Double(beeSample) * 100
    }

    private var level: MiteLevel {
        if percent >= 6 { return .treat }
        if percent >= 3 { return .watch }
        return .clear
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("When") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section("Colony") {
                    Toggle("Queen seen", isOn: $queenSeen)
                    Toggle("Eggs or young larvae", isOn: $eggsSeen)
                    Stepper(value: $broodFrames, in: 0...20) {
                        Text("Brood frames \(broodFrames)")
                    }
                    Stepper(value: $beeFrames, in: 0...30) {
                        Text("Frames covered with bees \(beeFrames)")
                    }
                }

                Section("Stores") {
                    Stepper(value: $storesFrames, in: 0...20, step: 0.5) {
                        Text("Frames of stores \(storesFrames, specifier: "%.1f")")
                    }
                    Picker("Temperament", selection: $temperament) {
                        Text("1 - Very calm").tag(1)
                        Text("2 - Calm").tag(2)
                        Text("3 - Normal").tag(3)
                        Text("4 - Defensive").tag(4)
                        Text("5 - Hot").tag(5)
                    }
                }

                miteSection
                notesSection
            }
            .navigationTitle(hive.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
    }

    private var miteSection: some View {
        Section {
            Picker("Bees in sample", selection: $beeSample) {
                Text("100").tag(100)
                Text("200").tag(200)
                Text("300").tag(300)
            }
            Stepper(value: $varroaCount, in: 0...60) {
                Text("Mites counted \(varroaCount)")
            }
            HStack {
                Text("Infestation")
                Spacer()
                MiteBadge(level: level, percent: percent)
            }
            Text(level.advice)
                .font(.footnote)
                .foregroundStyle(.secondary)
        } header: {
            Text("Varroa wash count")
        } footer: {
            Text("Wash a known number of bees and count the mites. The percentage is mites per hundred bees.")
        }
    }

    private var notesSection: some View {
        Section("Notes") {
            TextField("Swarm cells, brood pattern, anything unusual", text: $notes, axis: .vertical)
                .lineLimit(2...5)
        }
    }

    private func save() {
        let record = Inspection(
            hiveID: hive.id,
            date: date,
            queenSeen: queenSeen,
            eggsSeen: eggsSeen,
            broodFrames: broodFrames,
            beeFrames: beeFrames,
            storesFrames: storesFrames,
            temperament: temperament,
            varroaCount: varroaCount,
            beeSample: beeSample,
            notes: notes
        )
        context.insert(record)
        try? context.save()
        dismiss()
    }
}
