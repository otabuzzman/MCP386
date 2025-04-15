import Foundation

public enum I80386Error: Error {
    case panic(_ info: String)
}

extension I80386Error: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .panic(let info):
            return NSLocalizedString("panic: \(info)", comment: "")
        }
    }
}

public class I80386 {
    // general registers, PM, p. 29 ff.
    var EAX: DWord = 0 // 0, PUSHA stack index, PM, p. 47
    var EDX: DWord = 0 // 1
    var ECX: DWord = 0x030E // 2
    var EBX: DWord = 0 // 3
    var ESP: DWord = 0 // 4
    var EBP: DWord = 0 // 5
    var ESI: DWord = 0 // 6
    var EDI: DWord = 0 // 7
    // separate register names (units)
    var AX: Word { get { EAX.lowOrderWord } set(word) { EAX.lowOrderWord = word } }
    var AL: Byte { get { AX.lowOrderByte  } set(byte) { AX.lowOrderByte  = byte } }
    var AH: Byte { get { AX.highOrderByte } set(byte) { AX.highOrderByte = byte } }
    var DX: Word { get { EDX.lowOrderWord } set(word) { EDX.lowOrderWord = word } }
    var DL: Byte { get { DX.lowOrderByte  } set(byte) { DX.lowOrderByte  = byte } }
    var DH: Byte { get { DX.highOrderByte } set(byte) { DX.highOrderByte = byte } }
    var CX: Word { get { ECX.lowOrderWord } set(word) { ECX.lowOrderWord = word } }
    var CL: Byte { get { CX.lowOrderByte  } set(byte) { CX.lowOrderByte  = byte } }
    var CH: Byte { get { CX.highOrderByte } set(byte) { CX.highOrderByte = byte } }
    var BX: Word { get { EBX.lowOrderWord } set(word) { EBX.lowOrderWord = word } }
    var BL: Byte { get { BX.lowOrderByte  } set(byte) { BX.lowOrderByte  = byte } }
    var BH: Byte { get { BX.highOrderByte } set(byte) { BX.highOrderByte = byte } }
    // segment registers
    private var _CS: QWord = 0 // PM, p. 97, 16 bit selector, 48 bit hidden descriptor
    private var _SS: QWord = 0
    private var _DS: QWord = 0
    private var _ES: QWord = 0
    private var _FS: QWord = 0
    private var _GS: QWord = 0
    var CS: Word { get { _CS.highOrderDWord.highOrderWord } set(word) { _CS.highOrderDWord.highOrderWord = word } }
    var SS: Word { get { _SS.highOrderDWord.highOrderWord } set(word) { _SS.highOrderDWord.highOrderWord = word } }
    var DS: Word { get { _DS.highOrderDWord.highOrderWord } set(word) { _DS.highOrderDWord.highOrderWord = word } }
    var ES: Word { get { _ES.highOrderDWord.highOrderWord } set(word) { _ES.highOrderDWord.highOrderWord = word } }
    var FS: Word { get { _FS.highOrderDWord.highOrderWord } set(word) { _FS.highOrderDWord.highOrderWord = word } }
    var GS: Word { get { _GS.highOrderDWord.highOrderWord } set(word) { _GS.highOrderDWord.highOrderWord = word } }
    // status and instruction registers
    var EFLAGS: DWord = 2
    var EIP: DWord = 0xFFF0
    // separate register names (units)
    var FLAGS: Word { get { EFLAGS.lowOrderWord } set(flags) { EFLAGS.lowOrderWord = flags } }
    var IP:    Word { get { EIP.lowOrderWord    } set(flags) { EIP.lowOrderWord    = flags } }
    // PM, p. 87 ff.
    // memory management registers, 48 (16+32) bit
    var GDTR: QWord = 0 // global descriptor table register
    var LDTR: QWord = 0 // local descriptor table register
    var IDTR: QWord = 0x03FF // interrupt descriptor table register
    var TR: QWord = 0 // task register
    // control registers
    var CR0: DWord = 0
    var CR2: DWord = 0
    var CR3: DWord = 0

    public init(ramSizeInBytes: DWord) throws {
        guard ramSizeInBytes % 4 == 0 else { throw I80386Error.panic("ramSizeInBytes \(ramSizeInBytes) not a multiple of 4") }
        memory = Memory(ramSizeInBytes)
    }

    // PM, p. 174
    public func reset() {
        EAX = 0
        EDX = 0x030E
        EIP = 0xFFF0
        CS = 0
        DS = 0
        ES = 0
        SS = 0
        FS = 0
        GS = 0
        IDTR = 0x03FF
        CR0 = 0
    }

    // PM, p. 412 ff.
    lazy var oneByteOpcodeMap: Array<()->()> = [
        /* 00 */ invalid,
        /* 01 */ invalid,
        /* 02 */ invalid,
        /* 03 */ invalid,
        /* 04 */ invalid,
        /* 05 */ invalid,
        /* 06 */ invalid,
        /* 07 */ invalid,
        /* 08 */ invalid,
        /* 09 */ invalid,
        /* 0A */ invalid,
        /* 0B */ invalid,
        /* 0C */ invalid,
        /* 0D */ invalid,
        /* 0E */ invalid,
        /* 0F */ invalid,
        /* 10 */ invalid,
        /* 11 */ invalid,
        /* 12 */ invalid,
        /* 13 */ invalid,
        /* 14 */ invalid,
        /* 15 */ invalid,
        /* 16 */ invalid,
        /* 17 */ invalid,
        /* 18 */ invalid,
        /* 19 */ invalid,
        /* 1A */ invalid,
        /* 1B */ invalid,
        /* 1C */ invalid,
        /* 1D */ invalid,
        /* 1E */ invalid,
        /* 1F */ invalid,
        /* 20 */ invalid,
        /* 21 */ invalid,
        /* 22 */ invalid,
        /* 23 */ invalid,
        /* 24 */ invalid,
        /* 25 */ invalid,
        /* 26 */ invalid,
        /* 27 */ invalid,
        /* 28 */ invalid,
        /* 29 */ invalid,
        /* 2A */ invalid,
        /* 2B */ invalid,
        /* 2C */ invalid,
        /* 2D */ invalid,
        /* 2E */ invalid,
        /* 2F */ invalid,
        /* 30 */ invalid,
        /* 31 */ invalid,
        /* 32 */ invalid,
        /* 33 */ invalid,
        /* 34 */ invalid,
        /* 35 */ invalid,
        /* 36 */ invalid,
        /* 37 */ invalid,
        /* 38 */ invalid,
        /* 39 */ invalid,
        /* 3A */ invalid,
        /* 3B */ invalid,
        /* 3C */ invalid,
        /* 3D */ invalid,
        /* 3E */ invalid,
        /* 3F */ invalid,
        /* 40 */ invalid,
        /* 41 */ invalid,
        /* 42 */ invalid,
        /* 43 */ invalid,
        /* 44 */ invalid,
        /* 45 */ invalid,
        /* 46 */ invalid,
        /* 47 */ invalid,
        /* 48 */ invalid,
        /* 49 */ invalid,
        /* 4A */ invalid,
        /* 4B */ invalid,
        /* 4C */ invalid,
        /* 4D */ invalid,
        /* 4E */ invalid,
        /* 4F */ invalid,
        /* 50 */ invalid,
        /* 51 */ invalid,
        /* 52 */ invalid,
        /* 53 */ invalid,
        /* 54 */ invalid,
        /* 55 */ invalid,
        /* 56 */ invalid,
        /* 57 */ invalid,
        /* 58 */ invalid,
        /* 59 */ invalid,
        /* 5A */ invalid,
        /* 5B */ invalid,
        /* 5C */ invalid,
        /* 5D */ invalid,
        /* 5E */ invalid,
        /* 5F */ invalid,
        /* 60 */ invalid,
        /* 61 */ invalid,
        /* 62 */ invalid,
        /* 63 */ invalid,
        /* 64 */ invalid,
        /* 65 */ invalid,
        /* 66 */ invalid,
        /* 67 */ invalid,
        /* 68 */ invalid,
        /* 69 */ invalid,
        /* 6A */ invalid,
        /* 6B */ invalid,
        /* 6C */ invalid,
        /* 6D */ invalid,
        /* 6E */ invalid,
        /* 6F */ invalid,
        /* 70 */ invalid,
        /* 71 */ invalid,
        /* 72 */ invalid,
        /* 73 */ invalid,
        /* 74 */ invalid,
        /* 75 */ invalid,
        /* 76 */ invalid,
        /* 77 */ invalid,
        /* 78 */ invalid,
        /* 79 */ invalid,
        /* 7A */ invalid,
        /* 7B */ invalid,
        /* 7C */ invalid,
        /* 7D */ invalid,
        /* 7E */ invalid,
        /* 7F */ invalid,
        /* 80 */ invalid,
        /* 81 */ invalid,
        /* 82 */ invalid,
        /* 83 */ invalid,
        /* 84 */ invalid,
        /* 85 */ invalid,
        /* 86 */ invalid,
        /* 87 */ invalid,
        /* 88 */ invalid,
        /* 89 */ invalid,
        /* 8A */ invalid,
        /* 8B */ invalid,
        /* 8C */ invalid,
        /* 8D */ invalid,
        /* 8E */ invalid,
        /* 8F */ invalid,
        /* 90 */ invalid,
        /* 91 */ invalid,
        /* 92 */ invalid,
        /* 93 */ invalid,
        /* 94 */ invalid,
        /* 95 */ invalid,
        /* 96 */ invalid,
        /* 97 */ invalid,
        /* 98 */ invalid,
        /* 99 */ invalid,
        /* 9A */ invalid,
        /* 9B */ invalid,
        /* 9C */ invalid,
        /* 9D */ invalid,
        /* 9E */ invalid,
        /* 9F */ invalid,
        /* A0 */ invalid,
        /* A1 */ invalid,
        /* A2 */ invalid,
        /* A3 */ invalid,
        /* A4 */ invalid,
        /* A5 */ invalid,
        /* A6 */ invalid,
        /* A7 */ invalid,
        /* A8 */ invalid,
        /* A9 */ invalid,
        /* AA */ invalid,
        /* AB */ invalid,
        /* AC */ invalid,
        /* AD */ invalid,
        /* AE */ invalid,
        /* AF */ invalid,
        /* B0 */ invalid,
        /* B1 */ invalid,
        /* B2 */ invalid,
        /* B3 */ invalid,
        /* B4 */ invalid,
        /* B5 */ invalid,
        /* B6 */ invalid,
        /* B7 */ invalid,
        /* B8 */ invalid,
        /* B9 */ invalid,
        /* BA */ invalid,
        /* BB */ invalid,
        /* BC */ invalid,
        /* BD */ invalid,
        /* BE */ invalid,
        /* BF */ invalid,
        /* C0 */ invalid,
        /* C1 */ invalid,
        /* C2 */ invalid,
        /* C3 */ invalid,
        /* C4 */ invalid,
        /* C5 */ invalid,
        /* C6 */ invalid,
        /* C7 */ invalid,
        /* C8 */ invalid,
        /* C9 */ invalid,
        /* CA */ invalid,
        /* CB */ invalid,
        /* CC */ invalid,
        /* CD */ invalid,
        /* CE */ invalid,
        /* CF */ invalid,
        /* D0 */ invalid,
        /* D1 */ invalid,
        /* D2 */ invalid,
        /* D3 */ invalid,
        /* D4 */ invalid,
        /* D5 */ invalid,
        /* D6 */ invalid,
        /* D7 */ invalid,
        /* D8 */ invalid,
        /* D9 */ invalid,
        /* DA */ invalid,
        /* DB */ invalid,
        /* DC */ invalid,
        /* DD */ invalid,
        /* DE */ invalid,
        /* DF */ invalid,
        /* E0 */ invalid,
        /* E1 */ invalid,
        /* E2 */ invalid,
        /* E3 */ invalid,
        /* E4 */ invalid,
        /* E5 */ invalid,
        /* E6 */ invalid,
        /* E7 */ invalid,
        /* E8 */ invalid,
        /* E9 */ invalid,
        /* EA */ invalid,
        /* EB */ invalid,
        /* EC */ invalid,
        /* ED */ invalid,
        /* EE */ invalid,
        /* EF */ invalid,
        /* F0 */ invalid,
        /* F1 */ invalid,
        /* F2 */ invalid,
        /* F3 */ invalid,
        /* F4 */ invalid,
        /* F5 */ invalid,
        /* F6 */ invalid,
        /* F7 */ invalid,
        /* F8 */ invalid,
        /* F9 */ invalid,
        /* FA */ invalid,
        /* FB */ invalid,
        /* FC */ invalid,
        /* FD */ invalid,
        /* FE */ invalid,
        /* FF */ invalid,
    ]
    lazy var twoByteOpcodeMap: Array<()->()> = [
        /* 00 */ invalid,
        /* 01 */ invalid,
        /* 02 */ invalid,
        /* 03 */ invalid,
        /* 04 */ invalid,
        /* 05 */ invalid,
        /* 06 */ invalid,
        /* 07 */ invalid,
        /* 08 */ invalid,
        /* 09 */ invalid,
        /* 0A */ invalid,
        /* 0B */ invalid,
        /* 0C */ invalid,
        /* 0D */ invalid,
        /* 0E */ invalid,
        /* 0F */ invalid,
        /* 10 */ invalid,
        /* 11 */ invalid,
        /* 12 */ invalid,
        /* 13 */ invalid,
        /* 14 */ invalid,
        /* 15 */ invalid,
        /* 16 */ invalid,
        /* 17 */ invalid,
        /* 18 */ invalid,
        /* 19 */ invalid,
        /* 1A */ invalid,
        /* 1B */ invalid,
        /* 1C */ invalid,
        /* 1D */ invalid,
        /* 1E */ invalid,
        /* 1F */ invalid,
        /* 20 */ invalid,
        /* 21 */ invalid,
        /* 22 */ invalid,
        /* 23 */ invalid,
        /* 24 */ invalid,
        /* 25 */ invalid,
        /* 26 */ invalid,
        /* 27 */ invalid,
        /* 28 */ invalid,
        /* 29 */ invalid,
        /* 2A */ invalid,
        /* 2B */ invalid,
        /* 2C */ invalid,
        /* 2D */ invalid,
        /* 2E */ invalid,
        /* 2F */ invalid,
        /* 30 */ invalid,
        /* 31 */ invalid,
        /* 32 */ invalid,
        /* 33 */ invalid,
        /* 34 */ invalid,
        /* 35 */ invalid,
        /* 36 */ invalid,
        /* 37 */ invalid,
        /* 38 */ invalid,
        /* 39 */ invalid,
        /* 3A */ invalid,
        /* 3B */ invalid,
        /* 3C */ invalid,
        /* 3D */ invalid,
        /* 3E */ invalid,
        /* 3F */ invalid,
        /* 40 */ invalid,
        /* 41 */ invalid,
        /* 42 */ invalid,
        /* 43 */ invalid,
        /* 44 */ invalid,
        /* 45 */ invalid,
        /* 46 */ invalid,
        /* 47 */ invalid,
        /* 48 */ invalid,
        /* 49 */ invalid,
        /* 4A */ invalid,
        /* 4B */ invalid,
        /* 4C */ invalid,
        /* 4D */ invalid,
        /* 4E */ invalid,
        /* 4F */ invalid,
        /* 50 */ invalid,
        /* 51 */ invalid,
        /* 52 */ invalid,
        /* 53 */ invalid,
        /* 54 */ invalid,
        /* 55 */ invalid,
        /* 56 */ invalid,
        /* 57 */ invalid,
        /* 58 */ invalid,
        /* 59 */ invalid,
        /* 5A */ invalid,
        /* 5B */ invalid,
        /* 5C */ invalid,
        /* 5D */ invalid,
        /* 5E */ invalid,
        /* 5F */ invalid,
        /* 60 */ invalid,
        /* 61 */ invalid,
        /* 62 */ invalid,
        /* 63 */ invalid,
        /* 64 */ invalid,
        /* 65 */ invalid,
        /* 66 */ invalid,
        /* 67 */ invalid,
        /* 68 */ invalid,
        /* 69 */ invalid,
        /* 6A */ invalid,
        /* 6B */ invalid,
        /* 6C */ invalid,
        /* 6D */ invalid,
        /* 6E */ invalid,
        /* 6F */ invalid,
        /* 70 */ invalid,
        /* 71 */ invalid,
        /* 72 */ invalid,
        /* 73 */ invalid,
        /* 74 */ invalid,
        /* 75 */ invalid,
        /* 76 */ invalid,
        /* 77 */ invalid,
        /* 78 */ invalid,
        /* 79 */ invalid,
        /* 7A */ invalid,
        /* 7B */ invalid,
        /* 7C */ invalid,
        /* 7D */ invalid,
        /* 7E */ invalid,
        /* 7F */ invalid,
        /* 80 */ invalid,
        /* 81 */ invalid,
        /* 82 */ invalid,
        /* 83 */ invalid,
        /* 84 */ invalid,
        /* 85 */ invalid,
        /* 86 */ invalid,
        /* 87 */ invalid,
        /* 88 */ invalid,
        /* 89 */ invalid,
        /* 8A */ invalid,
        /* 8B */ invalid,
        /* 8C */ invalid,
        /* 8D */ invalid,
        /* 8E */ invalid,
        /* 8F */ invalid,
        /* 90 */ invalid,
        /* 91 */ invalid,
        /* 92 */ invalid,
        /* 93 */ invalid,
        /* 94 */ invalid,
        /* 95 */ invalid,
        /* 96 */ invalid,
        /* 97 */ invalid,
        /* 98 */ invalid,
        /* 99 */ invalid,
        /* 9A */ invalid,
        /* 9B */ invalid,
        /* 9C */ invalid,
        /* 9D */ invalid,
        /* 9E */ invalid,
        /* 9F */ invalid,
        /* A0 */ invalid,
        /* A1 */ invalid,
        /* A2 */ invalid,
        /* A3 */ invalid,
        /* A4 */ invalid,
        /* A5 */ invalid,
        /* A6 */ invalid,
        /* A7 */ invalid,
        /* A8 */ invalid,
        /* A9 */ invalid,
        /* AA */ invalid,
        /* AB */ invalid,
        /* AC */ invalid,
        /* AD */ invalid,
        /* AE */ invalid,
        /* AF */ invalid,
        /* B0 */ invalid,
        /* B1 */ invalid,
        /* B2 */ invalid,
        /* B3 */ invalid,
        /* B4 */ invalid,
        /* B5 */ invalid,
        /* B6 */ invalid,
        /* B7 */ invalid,
        /* B8 */ invalid,
        /* B9 */ invalid,
        /* BA */ invalid,
        /* BB */ invalid,
        /* BC */ invalid,
        /* BD */ invalid,
        /* BE */ invalid,
        /* BF */ invalid,
        /* C0 */ invalid,
        /* C1 */ invalid,
        /* C2 */ invalid,
        /* C3 */ invalid,
        /* C4 */ invalid,
        /* C5 */ invalid,
        /* C6 */ invalid,
        /* C7 */ invalid,
        /* C8 */ invalid,
        /* C9 */ invalid,
        /* CA */ invalid,
        /* CB */ invalid,
        /* CC */ invalid,
        /* CD */ invalid,
        /* CE */ invalid,
        /* CF */ invalid,
        /* D0 */ invalid,
        /* D1 */ invalid,
        /* D2 */ invalid,
        /* D3 */ invalid,
        /* D4 */ invalid,
        /* D5 */ invalid,
        /* D6 */ invalid,
        /* D7 */ invalid,
        /* D8 */ invalid,
        /* D9 */ invalid,
        /* DA */ invalid,
        /* DB */ invalid,
        /* DC */ invalid,
        /* DD */ invalid,
        /* DE */ invalid,
        /* DF */ invalid,
        /* E0 */ invalid,
        /* E1 */ invalid,
        /* E2 */ invalid,
        /* E3 */ invalid,
        /* E4 */ invalid,
        /* E5 */ invalid,
        /* E6 */ invalid,
        /* E7 */ invalid,
        /* E8 */ invalid,
        /* E9 */ invalid,
        /* EA */ invalid,
        /* EB */ invalid,
        /* EC */ invalid,
        /* ED */ invalid,
        /* EE */ invalid,
        /* EF */ invalid,
        /* F0 */ invalid,
        /* F1 */ invalid,
        /* F2 */ invalid,
        /* F3 */ invalid,
        /* F4 */ invalid,
        /* F5 */ invalid,
        /* F6 */ invalid,
        /* F7 */ invalid,
        /* F8 */ invalid,
        /* F9 */ invalid,
        /* FA */ invalid,
        /* FB */ invalid,
        /* FC */ invalid,
        /* FD */ invalid,
        /* FE */ invalid,
        /* FF */ invalid,
    ]

    lazy var invalid = { [self] in print(String(format: "0x%08X 0x%02X", self.EIP, self.memory[EIP])) }

    public func stateCompact() -> String {
        String(format: "EAX      EBX      ECX      EDX      FLAGS                EIP      ESP\n%08X %08X %08X %08X %@|%@|%@ %08X %08X\n", EAX, EBX, ECX, EDX, String(Int(EFLAGS.highOrderWord.lowOrderByte) & 0x3, radix: 2, padToLength: 2), String(Int(EFLAGS.lowOrderWord.highOrderByte), radix: 2, padToLength: 8), String(Int(EFLAGS.lowOrderWord.lowOrderByte), radix: 2, padToLength: 8), EIP, ESP)
    }

    private var memory: Memory
}

// PM, p. 16
enum Mode {
    case protected
    case realAddress
    case virtual8086
}

// PM, p. 34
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

// PM, p. 44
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

// PM, p. 87 ff.
enum Cr0: DWord {
    case PE = 0x00000001
    case MP = 0x00000002
    case EM = 0x00000004
    case TS = 0x00000008
    case ET = 0x00000010
    case PG = 0x80000000
}

extension String {
    public init(_ value: Int, radix: Int, padToLength: Int = 0) {
        assert(radix == 2 || radix == 8 || radix == 10 || radix == 16, "radix must be 2, 8, 10 or 16")
        let radixDigitsMap = [
            2: 64,
            8: 22,
            10: 20,
            16: 8
        ]
        // global max function covered by String.max
        let max: (Int, Int) -> Int = { a, b in a > b ? a : b }
        let number = String(value, radix: radix, uppercase: true)
        let zeroes: Int
        switch padToLength {
        case 0: // no padding
            zeroes = padToLength
        case -1: // pad to maximum digits count
            let digits = radixDigitsMap[radix]!
            zeroes = max(digits - number.count, 0)
        default: // pad to given digits count
            let digits = padToLength
            zeroes = max(digits - number.count, 0)
        }
        self = String(repeating: "0", count: zeroes) + number
    }
}
