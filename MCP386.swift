import SwiftUI

@main
struct MCP386: App {
    @State var processor = Processor()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(processor)
        }
    }
}
