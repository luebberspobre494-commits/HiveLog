import SwiftUI
import SwiftData

struct RootView: View {
    var body: some View {
        TabView {
            HivesView()
                .tabItem { Label("Hives", systemImage: "square.grid.2x2.fill") }

            TreatmentsView()
                .tabItem { Label("Treatments", systemImage: "cross.case.fill") }

            JournalView()
                .tabItem { Label("Journal", systemImage: "list.bullet.rectangle") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [Hive.self, Inspection.self, Treatment.self], inMemory: true)
}
