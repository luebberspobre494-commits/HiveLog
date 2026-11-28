import SwiftUI
import SwiftData

struct NewHiveView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var site = ""
    @State private var installedOn = Date.now
    @State private var queenYear = Calendar.current.component(.year, from: .now)
    @State private var queenMarked = false
    @State private var notes = ""

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Hive") {
                    TextField("Name, e.g. Hive A", text: $name)
                    TextField("Site or apiary", text: $site)
                    DatePicker("Installed", selection: $installedOn, displayedComponents: .date)
                }

                Section {
                    Stepper(value: $queenYear, in: 2000...2100) {
                        Text("Queen year \(String(queenYear))")
                    }
                    Toggle("Queen is marked", isOn: $queenMarked)
                } header: {
                    Text("Queen")
                } footer: {
                    Text("A marked queen is easier to find, and the year tells you when she is due for replacement.")
                }

                Section("Notes") {
                    TextField("Optional", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("New hive")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        let hive = Hive(
            name: name.trimmingCharacters(in: .whitespaces),
            site: site.trimmingCharacters(in: .whitespaces),
            installedOn: installedOn,
            queenYear: queenYear,
            queenMarked: queenMarked,
            notes: notes
        )
        context.insert(hive)
        try? context.save()
        dismiss()
    }
}
