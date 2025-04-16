extension I80386 {
    class Memory {
        var ram: UnsafeMutablePointer<Byte>
        
        init(_ byteCount: DWord) {
            ram = UnsafeMutableRawPointer.allocate(byteCount: Int(byteCount), alignment: 4).bindMemory(to: Byte.self, capacity: Int(byteCount) / 4)
        }

        deinit { ram.deallocate() }

        subscript(addr: OAddr) -> Byte {
            get { ram[Int(addr)] }
            set(byte) { ram[Int(addr)] = byte }
        }
    }
}

// PM, p. 92 ff.
enum SegmentDescriptor: QWord {
    case A    = 0x0000010000000000
    case TYPE = 0x00000F0000000000 // mask
    case S    = 0x0000100000000000 // system (0), code and data (1)
    case P    = 0x0000800000000000
    case DPL  = 0x0000600000000000 // mask
    case AVL  = 0x0010000000000000
    case X    = 0x0040000000000000
    case G    = 0x0080000000000000
}

extension QWord {
    var BASE: DWord { // PM, p. 92
        get {
            let bits31to24 = DWord(highOrderDWord.highOrderWord.highOrderByte)
            let bits23to16 = DWord(highOrderDWord.lowOrderWord.lowOrderByte)
            let lower = DWord(lowOrderDWord.highOrderWord)
            return bits31to24 << 24 + bits23to16 << 16 + lower
        }
        set(dword) {
            let bits31to24 = dword.highOrderWord.highOrderByte
            highOrderDWord.highOrderWord.highOrderByte = bits31to24
            let bits23to16 = dword.highOrderWord.lowOrderByte
            highOrderDWord.lowOrderWord.lowOrderByte = bits23to16
            let lower = dword.lowOrderWord
            lowOrderDWord.highOrderWord = lower
        }
    }

    var G: Bool {
        get {
            self & SegmentDescriptor.G.rawValue > 0
        }
        set(bool) {
            let flag = SegmentDescriptor.G.rawValue
            if bool { self |= flag } else { self &= ~flag }
        }
    }

    var LIMIT: DWord { // PM, p. 92
        get {
            let upper = DWord(highOrderDWord.highOrderWord.lowOrderByte & 0xF)
            let lower = DWord(lowOrderDWord.lowOrderWord)
            let limit = upper << 16 + lower
            return G ? limit << 12 + 0xFFF : limit
        }
        set(dword) {
            let upper = dword.highOrderWord.lowOrderByte & 0xF
            highOrderDWord.highOrderWord.lowOrderByte &= 0xF
            highOrderDWord.highOrderWord.lowOrderByte |= upper
            let lower = dword.lowOrderWord
            lowOrderDWord.lowOrderWord &= 0xFFFF
            lowOrderDWord.lowOrderWord = lower
        }
    }
}

// PM, p. 96
enum SegmentSelector: Word {
    case RPL = 0x0003 // mask
    case TI  = 0x0040
}

extension Word {
    var index: Word { self >> 3 }
}

// PM, p. 100
enum Entry: DWord {
    case P  = 0x00000001
    case RW = 0x00000002
    case US = 0x00000004
    case A  = 0x00000020
    case D  = 0x00000040
}

// PM, p. 108
enum DataSegmentDescriptor: QWord {
    case W = 0x0000000000000200
    case E = 0x0000000000000400
    case B = 0x0040000000000000
}

enum ExecutableSegmentDescriptor: QWord {
    case R = 0x0000000000000200
    case C = 0x0000000000000400
    case D = 0x0040000000000000
}

// PM, p. 110
enum Type: Int {
    case available286TSS   = 1
    case LDT
    case busy286TSS
    case callGate
    case taskGate
    case i286InterruptGate
    case i286TrapGate
    case available386TSS   = 9
    case busy386TSS        = 11
    case i386CallGate
    case i386InterruptGate = 14
    case i386TrapGate
}
