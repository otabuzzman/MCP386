extension I80386 {
    public class Memory {
        private var ram: UnsafeMutablePointer<Byte>
        
        public init(_ byteCount: DWord) {
            ram = UnsafeMutableRawPointer.allocate(byteCount: Int(byteCount), alignment: 4).bindMemory(to: Byte.self, capacity: Int(byteCount) / 4)
        }

        deinit { ram.deallocate() }

        subscript(addr: Addr) -> Byte {
            get { ram[Int(addr)] }
            set(byte) { ram[Int(addr)] = byte }
        }
    }
}

// RM, p. 92 ff.
enum SegmentDescriptor: QWord {
    case A    = 0x0000010000000000
    case type = 0x00000F0000000000 // mask
    case S    = 0x0000100000000000 // system (0), code and data (1)
    case P    = 0x0000800000000000
    case DPL  = 0x0000600000000000 // mask
    case AVL  = 0x0010000000000000
    case X    = 0x0040000000000000
    case G    = 0x0080000000000000
}

extension QWord {
    var limit: DWord {
        self & SegmentDescriptor.G.rawValue > 0 ? DWord(lowOrderDWord.lowOrderWord << 12 | 0xFFF) : lowOrderDWord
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

// RM, p. 100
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
