import SwiftUI

import Free86

@Observable
class Device {
    let mem: MemoryIO<DWord>
    var cpu: Free86<CustomIO<DWord, DWord>>!  // safe to force-unwrap

    init(io: CustomIO<DWord, DWord>? = nil) {
        mem = MemoryIO<DWord>(capacity: 16 * 1024 * 1024)  // 16 MB
        cpu = Free86(memory: mem, io: io)
    }
}

class CustomIO<A: PhysicalAddress, E: FixedWidthInteger & UnsignedInteger>: IsolatedIO {
    typealias Address = A
    typealias Element = E

    var mapping: [A: AnyIOPort] = [:]

    private let rd: (A) -> E
    private let wr: (A, E) -> Void

    init(rdAnyPortAddress: @escaping (A) -> E, wrAnyPortAddress: @escaping (A, E) -> Void) {
        rd = rdAnyPortAddress
        wr = wrAnyPortAddress
    }

    subscript (address: A) -> Element {
        get { rd(address) }
        set { wr(address, newValue) }
    }
}
