import SwiftUI
import SwiftData

@main
struct HiveLogApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [Hive.self, Inspection.self, Treatment.self])
    }
}
