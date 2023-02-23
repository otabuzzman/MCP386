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
    var lowByte: Byte {
        get { Byte(self & 0x00FF) }
        set(byte) { self = (self & 0xFF00) + Word(byte) }
    }
    var highByte: Byte {
        get { Byte((self & 0xFF00) >> 8) }
        set(byte) { self = (self & 0x00FF) + Word(byte) << 8 }
    }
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

    // take ``this'' DWord as EFLAGS register
    mutating func check(_ flag: Flag) -> Bool { self & flag.rawValue > 0 }
    mutating func raise(_ flag: Flag) { self |= flag.rawValue }
    mutating func clear(_ flag: Flag) { self &= ~flag.rawValue }
    mutating func set(_ flag: Flag, toCorrespondingBitValueIn: DWord) {
        self = self & ~flag.rawValue | toCorrespondingBitValueIn
    }
    var IOPL: DWord {
        get { (self & Flag.IOPL.rawValue) >> 12 }
        set(level) { self = self & ~Flag.IOPL.rawValue | (level & 3) << 12 }
    }
	// return Flag.PF.rawValue for ``this'' DWord
    var parity: DWord {
        // http://www.graphics.stanford.edu/~seander/bithacks.html#ParityParallel
        var pf = self ^ self >> 16
        pf ^= pf >> 8
        pf ^= pf >> 4
        pf &= 0xF
        return (0x6996 >> pf & 1) > 0 ? 0 : 4
    }
}

typealias NearPointer = DWord
struct FarPointer {
    var segment: Word
    var offset: DWord
}

// RM, p. 34
enum Flag: DWord {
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

public struct I80386 {
    // general registers, RM, p. 29 ff.
    private var EAX: DWord
    private var EBX: DWord
    private var ECX: DWord
    private var EDX: DWord
    private var EBP: DWord
    private var ESP: DWord
    private var ESI: DWord
    private var EDI: DWord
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
}
