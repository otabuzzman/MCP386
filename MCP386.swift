import SwiftUI

@main
struct MCP386: App {
    @State var device = Device()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(device)
        }
    }
}
