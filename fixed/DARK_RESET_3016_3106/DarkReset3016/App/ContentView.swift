import SwiftUI

struct ContentView: View {
    @StateObject private var bridge = DarkResetBridge()

    private static let background = Color(red: 5.0 / 255.0, green: 8.0 / 255.0, blue: 13.0 / 255.0)

    var body: some View {
        ZStack {
            Self.background.ignoresSafeArea()
            DarkResetWebView(bridge: bridge)
                .ignoresSafeArea()
        }
    }
}
