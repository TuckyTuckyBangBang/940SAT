import SwiftUI
import SwiftData

@main
struct _940SaturdaysApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(
                for: Child.self, DailyReflection.self, RoutineSettings.self, AppState.self
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
