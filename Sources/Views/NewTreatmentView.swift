import SwiftUI
import SwiftData

struct NewTreatmentView: View {
    let hive: Hive

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var product = ""
    @State private var startedOn = Date.now
    @State private var days = 1
    @State private var withdrawal = 0
    @State private var note = ""

    private var safeOn: Date {
        Calendar.current.date(byAdding: .day, value: withdrawal, to: startedOn) ?? startedOn
    }

    private var canSave: Bool {
        !product.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Product") {
                    TextField("e.g. Formic acid, oxalic dribble", text: $product)
                    DatePicker("Started", selection: $startedOn, displayedComponents: .date)
                    Stepper(value: $days, in: 1...90) {
                        Text("Course length \(days) day\(days == 1 ? "" : "s")")
                    }
                }

                Section {
                    Stepper(value: $withdrawal, in: 0...365) {
                        Text("Honey withdrawal \(withdrawal) days")
                    }
                    HStack {
                        Text("Supers back on")
                        Spacer()
                        Text(safeOn, format: .dateTime.day().month().year())
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Withdrawal period")
                } footer: {
                    Text("Check the label of the product you use. The countdown here keeps honey supers off until it is safe.")
                }

                Section("Notes") {
                    TextField("Optional", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("New treatment")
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
        let treatment = Treatment(
            hiveID: hive.id,
            product: product.trimmingCharacters(in: .whitespaces),
            startedOn: startedOn,
            days: days,
            honeyWithdrawalDays: withdrawal,
            note: note
        )
        context.insert(treatment)
        try? context.save()
        dismiss()
    }
}
