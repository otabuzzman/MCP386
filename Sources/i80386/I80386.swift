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

    // get Eflags.PF.rawValue for self
    var parity: DWord {
        // http://www.graphics.stanford.edu/~seander/bithacks.html#ParityParallel
        var pf = self ^ self >> 16
        pf ^= pf >> 8
        pf ^= pf >> 4
        pf &= 0xF
        return (0x6996 >> pf & 1) > 0 ? 0 : 4
    }
}

// RM, p. 34
enum Eflags: DWord {
    case CF = 0x00000001
    case PF = 0x00000004
    case AF = 0x00000010
    case ZF = 0x00000040
    case SF = 0x00000080
    case TF = 0x00000100
    case IF = 0x00000200
    case DF = 0x00000400
    case OF = 0x00000800
    case IOPL = 0x0003000 // mask
    case NT = 0x00004000
    case RF = 0x00010000
    case VM = 0x00020000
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

// RM, p. 87 ff.
enum Cr3: DWord {
    case PE = 0x00000001
    case MP = 0x00000002
    case EM = 0x00000004
    case TS = 0x00000008
    case ET = 0x00000010
    case PG = 0x80000000
}

public struct I80386 {
    // general registers, RM, p. 29 ff.
    private var EAX: DWord // 0, PUSHA stack index, RM, p. 47
    private var EBX: DWord // 3
    private var ECX: DWord // 1
    private var EDX: DWord // 2
    private var EBP: DWord // 5
    private var ESP: DWord // 4
    private var ESI: DWord // 6
    private var EDI: DWord // 7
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
    private var CS: Word
    private var SS: Word
    private var DS: Word
    private var ES: Word
    private var FS: Word
    private var GS: Word
    // status and instruction registers
    private var EFLAGS: DWord = 2 // 0b00000000_000000XX_0XXXXXXX_XX0X0X1X set by Intel
    private var EIP: DWord
    // separate register names (units)
    private var FLAGS: Word { get { EFLAGS.lowOrderWord } set(flags) { EFLAGS.lowOrderWord = flags } }
    private var IP:    Word { get { EIP.lowOrderWord    } set(flags) { EIP.lowOrderWord    = flags } }
    // RM, p. 87 ff.
    // memory management registers
    private var GDTR: DWord // global descriptor table register
    private var LDTR: DWord // local descriptor table register
    private var IDTR: DWord // interrupt descriptor table register
    private var TR: DWord // task register
    // control registers
    private var CR0: DWord
    private var CR2: DWord
    private var CR3: DWord
}
