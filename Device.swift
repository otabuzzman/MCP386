import SwiftUI

import Free86

@Observable
class Device {
    let mem: MemoryIO<DWord>
    var cpu: Free86
    
    init() {
        mem = MemoryIO<DWord>(capacity: 16 * 1024 * 1024)  // 16 MB
        cpu = Free86(memory: mem)
    }
}
