#if !os(Windows)

import SwiftUI

@main
struct Main: App {
    var body: some Scene {
        WindowGroup() {
            Image("chip-i80386-face")
        }
    }
}

#else // os(Windows)

import i80386

extension I80386 {
    static func main() {
        do {
            let cpu = try I80386(ramSizeInBytes: 0x10000)
            print(cpu.stateCompact())
        } catch { fatalError("\(error)") }
    }
}

I80386.main()

#endif
