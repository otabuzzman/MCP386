import i80386

#if os(iOS)

import SwiftUI

@main
struct Main: App {
    var body: some Scene {
        WindowGroup() {
            Image("chip-i80386-face")
        }
    }
}

#else

// comment #if os(Windows)
@main
extension I80386 {
    static func main() {
        do {
            let cpu = try I80386(ramSizeInBytes: 0x10000)
            print(cpu.stateCompact())
        } catch { fatalError("\(error)") }
    }
}

// comment #if os(macOS)
// I80386.main()

// TODO: try rename Main.swift

#endif
