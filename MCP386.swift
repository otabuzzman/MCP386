import SwiftUI
import Foundation

import Free86

/// hack to run code once after app start
fileprivate var started = false

@main
struct MCP386: App {
    @StateObject private var appFsm = Fsm(startWithState: .OFF)
    @State private var device: Device
    @State private var panels: Panels

    init() {
        let panels = Panels()
        let device = Device(io: CustomIO<DWord, DWord>(
            rdAnyPortAddress: { address in
                panels.upperBitGroupLabel = Constant.bitGroupLabelIOAddress
                panels.lowerBitGroupLabel = Constant.bitGroupLabelIOElement
                panels.upper = address
                return panels.lower
            },
            wrAnyPortAddress: { address, element in
                panels.upperBitGroupLabel = Constant.bitGroupLabelIOAddress
                panels.lowerBitGroupLabel = Constant.bitGroupLabelIOElement
                panels.upper = address
                panels.lower = element
            }
        ))
        self.device = device
        self.panels = panels

        UserDefaults.standard.registerDefaultsFromPlist()
        // appFsm.push(parameter: device)  // crashes app
        // appFsm.push(parameter: panels)
        // Task { try? await appFsm.transition(event: .INT) }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appFsm)
                .environment(device)
                .environment(panels)
                .onAppear {
                    /// hack to run code once after app start
                    if started { return }
                    defer { started = true }
                    appFsm.push(parameter: device)  // crashes app in init()
                    appFsm.push(parameter: panels)
                    Task { try? await appFsm.transition(event: .INI) }
                }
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
