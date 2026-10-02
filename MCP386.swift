import SwiftUI
import Foundation

@main
struct MCP386: App {
    @StateObject var appFsm = Fsm(startWithState: .OFF)
    @State var device = Device()
    @State var panels = Panels()

    init() {
        UserDefaults.standard.registerDefaultsFromPlist()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appFsm)
                .environment(device)
                .environment(panels)
        }
    }
}

extension UserDefaults {
    func registerDefaultsFromPlist(fileName: String = "Root") {
        guard
            let url = Bundle.main.url(forResource: fileName, withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let dict = try? PropertyListSerialization.propertyList(
                from: data, options: [],
                format: nil) as? [String: Any]
        else { return }
        self.register(defaults: dict)
    }
}
