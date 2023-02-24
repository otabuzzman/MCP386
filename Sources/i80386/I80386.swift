// RM, p. 16
enum Mode {
    case protected
    case realAddress
    case virtual8086
}

// RM, p. 24 ff.
typealias Byte = UInt8
typealias SByte = Int8
typealias Word = UInt16
typealias SWord = Int16
typealias DWord = UInt32
typealias SDWord = Int32
// RM, p. 48
typealias QWord = UInt64
typealias SQWord = Int64

extension Byte {
    // get sign-extension of ``this'' Byte (http://aggregate.org/MAGIC/#Sign%20Extension)
    var sext: Word { let x = SWord(self) ; return Word(bitPattern: x ^ x & 0x80 - x & 0x80) }
}

extension Word {
    var lowByte: Byte {
        get { Byte(self & 0x00FF) }
        set(byte) { self = (self & 0xFF00) + Word(byte) }
    }
    var highByte: Byte {
        get { Byte((self & 0xFF00) >> 8) }
        set(byte) { self = (self & 0x00FF) + Word(byte) << 8 }
    }
    // get sign-extension of ``this'' Word
    var sext: DWord { let x = SDWord(self) ; return DWord(bitPattern: x ^ x & 0x8000 - x & 0x8000) }
}

extension DWord {
    var lowWord: Word {
        get { Word(self & 0x0000FFFF) }
        set(word) { self = (self & 0xFFFF0000) + DWord(word) }
    }
    var highWord: Word {
        get { Word((self & 0xFFFF0000) >> 16) }
        set(word) { self = (self & 0x0000FFFF) + DWord(word) << 16 }
    }
    // take ``this'' DWord as EFLAGS and CR0 register
    mutating func check(_ flag: EFlag) -> Bool { self & flag.rawValue > 0 }
    mutating func raise(_ flag: EFlag) { self |= flag.rawValue }
    mutating func clear(_ flag: EFlag) { self &= ~flag.rawValue }
    mutating func set(_ flag: EFlag, toCorrespondingBitValueIn: DWord) {
        self = self & ~flag.rawValue | toCorrespondingBitValueIn
    }
    mutating func check(_ flag: CFlag) -> Bool { self & flag.rawValue > 0 }
    mutating func raise(_ flag: CFlag) { self |= flag.rawValue }
    mutating func clear(_ flag: CFlag) { self &= ~flag.rawValue }
    mutating func set(_ flag: CFlag, toCorrespondingBitValueIn: DWord) {
        self = self & ~flag.rawValue | toCorrespondingBitValueIn
    }
    var IOPL: DWord {
        get { (self & EFlag.IOPL.rawValue) >> 12 }
        set(level) { self = self & ~EFlag.IOPL.rawValue | (level & 3) << 12 }
    }
	// get Flag.PF.rawValue for ``this'' DWord
    var parity: DWord {
        // http://www.graphics.stanford.edu/~seander/bithacks.html#ParityParallel
        var pf = self ^ self >> 16
        pf ^= pf >> 8
        pf ^= pf >> 4
        pf &= 0xF
        return (0x6996 >> pf & 1) > 0 ? 0 : 4
    }
    // get sign-extension of ``this'' DWord
    var sext: QWord { let x = SQWord(self) ; return QWord(bitPattern: x ^ x & 0x80000000 - x & 0x80000000) }
}

// RM, p. 34
enum EFlag: DWord {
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

// RM, p. 87
enum CFlag: DWord {
    case PE = 0x00000001
    case MP = 0x00000002
    case EM = 0x00000004
    case TS = 0x00000008
    case ET = 0x00000010
    case PG = 0x80000000
}

// RM, p. 44
enum Exception: Int {
    case divideError
    case debugExceptions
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
    private var AX: Word { get { EAX.lowWord } set(word) { EAX.lowWord = word } }
    private var AL: Byte { get { AX.lowByte } set(byte) { AX.lowByte = byte } }
    private var AH: Byte { get { AX.highByte } set(byte) { AX.highByte = byte } }
    private var BX: Word { get { EBX.lowWord } set(word) { EBX.lowWord = word } }
    private var BL: Byte { get { BX.lowByte } set(byte) { BX.lowByte = byte } }
    private var BH: Byte { get { BX.highByte } set(byte) { BX.highByte = byte } }
    private var CX: Word { get { ECX.lowWord } set(word) { ECX.lowWord = word } }
    private var CL: Byte { get { CX.lowByte } set(byte) { CX.lowByte = byte } }
    private var CH: Byte { get { CX.highByte } set(byte) { CX.highByte = byte } }
    private var DX: Word { get { EDX.lowWord } set(word) { EDX.lowWord = word } }
    private var DL: Byte { get { DX.lowByte } set(byte) { DX.lowByte = byte } }
    private var DH: Byte { get { DX.highByte } set(byte) { DX.highByte = byte } }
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
    private var FLAGS: Word { get { EFLAGS.lowWord } set(flags) { EFLAGS.lowWord = flags } }
    private var IP: Word { get { EIP.lowWord } set(flags) { EIP.lowWord = flags } }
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
