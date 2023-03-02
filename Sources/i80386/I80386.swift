// RM, p. 16
enum Mode {
    case protected
    case realAddress
    case virtual8086
}

// RM, p. 24 ff.
typealias Byte = UInt8
typealias Word = UInt16
typealias DWord = UInt32

extension Word {
    var lowOrderByte: Byte {
        get { Byte(self & 0x00FF) }
        set(byte) { self = (self & 0xFF00) + Word(byte) }
    }
    var highOrderByte: Byte {
        get { Byte((self & 0xFF00) >> 8) }
        set(byte) { self = (self & 0x00FF) + Word(byte) << 8 }
    }
}

extension DWord {
    var lowOrderWord: Word {
        get { Word(self & 0x0000FFFF) }
        set(word) { self = (self & 0xFFFF0000) + DWord(word) }
    }
    var highOrderWord: Word {
        get { Word((self & 0xFFFF0000) >> 16) }
        set(word) { self = (self & 0x0000FFFF) + DWord(word) << 16 }
    }
}

// RM, p. 34
enum Eflags: DWord {
    case CF = 0x00000001
    case PF = 0x00000004
    case AF = 0x00000010
    case ZF = 0x00000040
    case SF = 0x00000080
    case TF = 0x00000100 // systems flag
    case IF = 0x00000200 // systems flag
    case DF = 0x00000400
    case OF = 0x00000800
    case IOPL = 0x0003000 // mask
    case NT = 0x00004000 // systems flag
    case RF = 0x00010000 // systems flag
    case VM = 0x00020000 // systems flag
}

// http://www.graphics.stanford.edu/~seander/bithacks.html#ParityParallel
func parityFlag(for value: QWord) -> DWord {
    var parity = DWord(truncatingIfNeeded: value ^ value >> 32)
    parity ^= parity >> 16
    parity ^= parity >> 8
    parity ^= parity >> 4
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}

func parityFlag(for value: DWord) -> DWord {
    var parity = value ^ value >> 16
    parity ^= parity >> 8
    parity ^= parity >> 4
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}

func parityFlag(for value: Word) -> DWord {
    var parity = DWord(value ^ value >> 8)
    parity ^= parity >> 4
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}

func parityFlag(for value: Byte) -> DWord {
    var parity = DWord(value ^ value >> 4)
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}

// RM, p. 44
enum ExceptionsAndInterrupts: Int {
    case divideError
    case debugException
    case NMIInterrupt
    case breakpoint
    case INTODetectedOverflow
    case BOUNDRangeExceeded
    case invalidOpcode
    case coprocessorNotAvailable
    case doubleException
    case coprocessorSegmentOverrun
    case invalidTaskStateSegment
    case segmentNotPresent
    case stackFault
    case generalProtection
    case pageFault
    case coprocessorError = 16 // bit 15 reservered
}

// RM, p. 48
typealias QWord = UInt64

extension QWord {
    var lowOrderDWord: DWord {
        get { DWord(self & 0x00000000FFFFFFFF) }
        set(dword) { self = (self & 0xFFFFFFFF00000000) + QWord(dword) }
    }
    var highOrderDWord: DWord {
        get { DWord((self & 0xFFFFFFFF00000000) >> 32) }
        set(dword) { self = (self & 0x00000000FFFFFFFF) + QWord(dword) << 32 }
    }
}

// RM, p. 87 ff.
enum Cr0: DWord {
    case PE = 0x00000001
    case MP = 0x00000002
    case EM = 0x00000004
    case TS = 0x00000008
    case ET = 0x00000010
    case PG = 0x80000000
}

public class I80386 {
    // general registers, RM, p. 29 ff.
    private var EAX: DWord = 0 // 0, PUSHA stack index, RM, p. 47
    private var EBX: DWord = 0 // 3
    private var ECX: DWord = 0 // 1
    private var EDX: DWord = 0x030E // 2
    private var EBP: DWord = 0 // 5
    private var ESP: DWord = 0 // 4
    private var ESI: DWord = 0 // 6
    private var EDI: DWord = 0 // 7
    // separate register names (units)
    private var AX: Word { get { EAX.lowOrderWord } set(word) { EAX.lowOrderWord = word } }
    private var AL: Byte { get { AX.lowOrderByte  } set(byte) { AX.lowOrderByte  = byte } }
    private var AH: Byte { get { AX.highOrderByte } set(byte) { AX.highOrderByte = byte } }
    private var BX: Word { get { EBX.lowOrderWord } set(word) { EBX.lowOrderWord = word } }
    private var BL: Byte { get { BX.lowOrderByte  } set(byte) { BX.lowOrderByte  = byte } }
    private var BH: Byte { get { BX.highOrderByte } set(byte) { BX.highOrderByte = byte } }
    private var CX: Word { get { ECX.lowOrderWord } set(word) { ECX.lowOrderWord = word } }
    private var CL: Byte { get { CX.lowOrderByte  } set(byte) { CX.lowOrderByte  = byte } }
    private var CH: Byte { get { CX.highOrderByte } set(byte) { CX.highOrderByte = byte } }
    private var DX: Word { get { EDX.lowOrderWord } set(word) { EDX.lowOrderWord = word } }
    private var DL: Byte { get { DX.lowOrderByte  } set(byte) { DX.lowOrderByte  = byte } }
    private var DH: Byte { get { DX.highOrderByte } set(byte) { DX.highOrderByte = byte } }
    // segment registers
    private var CS: QWord = 0 // PM, p. 97, 16 bit selector, 48 bit hidden descriptor
    private var SS: QWord = 0
    private var DS: QWord = 0
    private var ES: QWord = 0
    private var FS: QWord = 0
    private var GS: QWord = 0
    // status and instruction registers
    private var EFLAGS: DWord = 2
    private var EIP: DWord = 0x0000FFF0
    // separate register names (units)
    private var FLAGS: Word { get { EFLAGS.lowOrderWord } set(flags) { EFLAGS.lowOrderWord = flags } }
    private var IP:    Word { get { EIP.lowOrderWord    } set(flags) { EIP.lowOrderWord    = flags } }
    // RM, p. 87 ff.
    // memory management registers
    private var GDTR: QWord = 0 // global descriptor table register, 48 bit
    private var LDTR: QWord = 0 // local descriptor table register, 48 bit
    private var IDTR: QWord = 0x03FF // interrupt descriptor table register, 48 bit
    private var TR: QWord = 0 // task register, 48 bit
    // control registers
    private var CR0: DWord = 0
    private var CR2: DWord = 0
    private var CR3: DWord = 0

    // PM, p. 174
    func reset() {
        EAX = 0
        EDX = 0x030E
        EIP = 0x0000FFF0
        CS = 0
        DS = 0
        ES = 0
        SS = 0
        FS = 0
        GS = 0
        IDTR = 0x03FF
        CR0 = 0
    }
}
