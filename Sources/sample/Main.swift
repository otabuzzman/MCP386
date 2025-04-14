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

@main
extension I80386 {
    static func main() {
        let cpu = I80386(ramSizeInBytes: 0x100000)
        
        print(cpu)
    }
}

#endif
