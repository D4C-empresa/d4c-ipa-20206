import SwiftUI

@main
struct DarkResetApp: App {
    init() {
        DarkResetPaths.ensureDirectories()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
