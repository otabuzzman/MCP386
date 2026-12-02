import SwiftUI

import Free86

@Observable
class Device {
    let mem: MemoryIO<DWord>
    var cpu: Free86<CustomIO<DWord, DWord>>

    init() {
        let io = CustomIO<DWord, DWord>()
        mem = MemoryIO<DWord>(capacity: 16 * 1024 * 1024)  // 16 MB
        cpu = Free86(memory: mem, io: io)
    }
}

class CustomIO<A: PhysicalAddress, E: FixedWidthInteger & UnsignedInteger>: IsolatedIO {
    typealias Address = A
    typealias Element = E

    var mapping: [A: AnyIOPort]

    init() { mapping = [:] }

    subscript (address: A) -> Element {
        get {
            print(String(format: "Ix%08X : 0", address as! CVarArg))
            return .zero
        }
        set {
            print(String(format: "0x%08X : %08X", address as! CVarArg, newValue as! CVarArg))
        }
    }
}
