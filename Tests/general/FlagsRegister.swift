import XCTest
@testable import i80386

final class FlagsRegister: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testRaiseClearEFlags() throws {
        [
            (eflags: DWord(0x00000000), flag: EFlag.CF, raise: true,  expect: DWord(0b00000000_00000000_00000000_00000001)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.CF, raise: false, expect: DWord(0b11111111_11111111_11111111_11111110)),
            (eflags: DWord(0x00000000), flag: EFlag.PF, raise: true,  expect: DWord(0b00000000_00000000_00000000_00000100)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.PF, raise: false, expect: DWord(0b11111111_11111111_11111111_11111011)),
            (eflags: DWord(0x00000000), flag: EFlag.AF, raise: true,  expect: DWord(0b00000000_00000000_00000000_00010000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.AF, raise: false, expect: DWord(0b11111111_11111111_11111111_11101111)),
            (eflags: DWord(0x00000000), flag: EFlag.ZF, raise: true,  expect: DWord(0b00000000_00000000_00000000_01000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.ZF, raise: false, expect: DWord(0b11111111_11111111_11111111_10111111)),
            (eflags: DWord(0x00000000), flag: EFlag.SF, raise: true,  expect: DWord(0b00000000_00000000_00000000_10000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.SF, raise: false, expect: DWord(0b11111111_11111111_11111111_01111111)),
            (eflags: DWord(0x00000000), flag: EFlag.TF, raise: true,  expect: DWord(0b00000000_00000000_00000001_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.TF, raise: false, expect: DWord(0b11111111_11111111_11111110_11111111)),
            (eflags: DWord(0x00000000), flag: EFlag.IF, raise: true,  expect: DWord(0b00000000_00000000_00000010_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.IF, raise: false, expect: DWord(0b11111111_11111111_11111101_11111111)),
            (eflags: DWord(0x00000000), flag: EFlag.DF, raise: true,  expect: DWord(0b00000000_00000000_00000100_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.DF, raise: false, expect: DWord(0b11111111_11111111_11111011_11111111)),
            (eflags: DWord(0x00000000), flag: EFlag.OF, raise: true,  expect: DWord(0b00000000_00000000_00001000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.OF, raise: false, expect: DWord(0b11111111_11111111_11110111_11111111)),
            (eflags: DWord(0x00000000), flag: EFlag.NT, raise: true,  expect: DWord(0b00000000_00000000_01000000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.NT, raise: false, expect: DWord(0b11111111_11111111_10111111_11111111)),
            (eflags: DWord(0x00000000), flag: EFlag.RF, raise: true,  expect: DWord(0b00000000_00000001_00000000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.RF, raise: false, expect: DWord(0b11111111_11111110_11111111_11111111)),
            (eflags: DWord(0x00000000), flag: EFlag.VM, raise: true,  expect: DWord(0b00000000_00000010_00000000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: EFlag.VM, raise: false, expect: DWord(0b11111111_11111101_11111111_11111111)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var eflags = testCase.eflags

            if testCase.raise {
                eflags.raise(testCase.flag)
            } else {
                eflags.clear(testCase.flag)
            }

            let msg = "\(testCase.raise ? "raise" : "clear") EFlag.\(testCase.flag)"
            XCTAssertEqual(eflags, testCase.expect, msg)
            XCTAssertEqual(eflags.check(testCase.flag), testCase.raise, msg)
        }
    }

    func testSetEFlags() throws {
        [
            (eflags: DWord(0xAA55AA55), flag: CFlag.PE, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.PE, set: false, expect: DWord(0b10101010_01010101_10101010_01010100)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.MP, set: true,  expect: DWord(0b10101010_01010101_10101010_01010111)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.MP, set: false, expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.EM, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.EM, set: false, expect: DWord(0b10101010_01010101_10101010_01010001)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.TS, set: true,  expect: DWord(0b10101010_01010101_10101010_01011101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.TS, set: false, expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.ET, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.ET, set: false, expect: DWord(0b10101010_01010101_10101010_01000101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.PG, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: CFlag.PG, set: false, expect: DWord(0b00101010_01010101_10101010_01010101)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var eflags = testCase.eflags

            if testCase.set {
                eflags.set(testCase.flag, toCorrespondingBitValueIn: testCase.flag.rawValue)
            } else {
                eflags.set(testCase.flag, toCorrespondingBitValueIn: 0)
            }

            let msg = "set EFlag.\(testCase.flag) to \(testCase.set)"
            XCTAssertEqual(eflags, testCase.expect, msg)
        }
    }

    func testRaiseClearCFlags() throws {
        [
            (cflags: DWord(0x00000000), flag: CFlag.PE, raise: true,  expect: DWord(0b00000000_00000000_00000000_00000001)),
            (cflags: DWord(0xFFFFFFFF), flag: CFlag.PE, raise: false, expect: DWord(0b11111111_11111111_11111111_11111110)),
            (cflags: DWord(0x00000000), flag: CFlag.MP, raise: true,  expect: DWord(0b00000000_00000000_00000000_00000010)),
            (cflags: DWord(0xFFFFFFFF), flag: CFlag.MP, raise: false, expect: DWord(0b11111111_11111111_11111111_11111101)),
            (cflags: DWord(0x00000000), flag: CFlag.EM, raise: true,  expect: DWord(0b00000000_00000000_00000000_00000100)),
            (cflags: DWord(0xFFFFFFFF), flag: CFlag.EM, raise: false, expect: DWord(0b11111111_11111111_11111111_11111011)),
            (cflags: DWord(0x00000000), flag: CFlag.TS, raise: true,  expect: DWord(0b00000000_00000000_00000000_00001000)),
            (cflags: DWord(0xFFFFFFFF), flag: CFlag.TS, raise: false, expect: DWord(0b11111111_11111111_11111111_11110111)),
            (cflags: DWord(0x00000000), flag: CFlag.ET, raise: true,  expect: DWord(0b00000000_00000000_00000000_00010000)),
            (cflags: DWord(0xFFFFFFFF), flag: CFlag.ET, raise: false, expect: DWord(0b11111111_11111111_11111111_11101111)),
            (cflags: DWord(0x00000000), flag: CFlag.PG, raise: true,  expect: DWord(0b10000000_00000000_00000000_00000000)),
            (cflags: DWord(0xFFFFFFFF), flag: CFlag.PG, raise: false, expect: DWord(0b01111111_11111111_11111111_11111111)),
       ].forEach { testCase in
            tearDown()
            setUp()

            var cflags = testCase.cflags

            if testCase.raise {
                cflags.raise(testCase.flag)
            } else {
                cflags.clear(testCase.flag)
            }

            let msg = "\(testCase.raise ? "raise" : "clear") CFlag.\(testCase.flag)"
            XCTAssertEqual(cflags, testCase.expect, msg)
            XCTAssertEqual(cflags.check(testCase.flag), testCase.raise, msg)
        }
    }

    func testSetCFlags() throws {
        [
            (cflags: DWord(0xAA55AA55), flag: EFlag.CF, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (cflags: DWord(0xAA55AA55), flag: EFlag.CF, set: false, expect: DWord(0b10101010_01010101_10101010_01010100)),
            (cflags: DWord(0xAA55AA55), flag: EFlag.PF, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (cflags: DWord(0xAA55AA55), flag: EFlag.PF, set: false, expect: DWord(0b10101010_01010101_10101010_01010001)),
            (cflags: DWord(0xAA55AA55), flag: EFlag.RF, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (cflags: DWord(0xAA55AA55), flag: EFlag.RF, set: false, expect: DWord(0b10101010_01010100_10101010_01010101)),
            (cflags: DWord(0xAA55AA55), flag: EFlag.VM, set: true,  expect: DWord(0b10101010_01010111_10101010_01010101)),
            (cflags: DWord(0xAA55AA55), flag: EFlag.VM, set: false, expect: DWord(0b10101010_01010101_10101010_01010101)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var cflags = testCase.cflags

            if testCase.set {
                cflags.set(testCase.flag, toCorrespondingBitValueIn: testCase.flag.rawValue)
            } else {
                cflags.set(testCase.flag, toCorrespondingBitValueIn: 0)
            }

            let msg = "set CFlag.\(testCase.flag) to \(testCase.set)"
            XCTAssertEqual(cflags, testCase.expect, msg)
        }
    }

    func testIOPLBits() throws {
        [
            (eflags: DWord(0xFFFFFFFF), iopl: DWord(0), expect: DWord(0b11111111_11111111_11001111_11111111)),
            (eflags: DWord(0x00000000), iopl: DWord(1), expect: DWord(0b00000000_00000000_00010000_00000000)),
            (eflags: DWord(0x00000000), iopl: DWord(2), expect: DWord(0b00000000_00000000_00100000_00000000)),
            (eflags: DWord(0x00000000), iopl: DWord(3), expect: DWord(0b00000000_00000000_00110000_00000000)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var eflags = testCase.eflags
            eflags.IOPL = testCase.iopl

            XCTAssertEqual(eflags, testCase.expect)
        }
    }

    func testIOPL() throws {
        [
            (eflags: DWord(0xFFFFFFFF), iopl: DWord(0), expect: DWord(0)),
            (eflags: DWord(0x00000000), iopl: DWord(1), expect: DWord(1)),
            (eflags: DWord(0x00000000), iopl: DWord(2), expect: DWord(2)),
            (eflags: DWord(0x00000000), iopl: DWord(3), expect: DWord(3)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var eflags = testCase.eflags
            eflags.IOPL = testCase.iopl

            XCTAssertEqual(eflags.IOPL, testCase.expect)
        }
    }

    func testParityGenerationBasic() throws {
        tearDown()
        setUp()

        let referenceParityLUT: [DWord] = [
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4,
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4,
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            0, 4, 4, 0, 4, 0, 0, 4, 4, 0, 0, 4, 0, 4, 4, 0,
            4, 0, 0, 4, 0, 4, 4, 0, 0, 4, 4, 0, 4, 0, 0, 4
        ]

        var generatedParityLUT = [DWord]()
        for dword: DWord in 0..<256 {
            generatedParityLUT.append(dword.parity)
        }

        for i in 0..<generatedParityLUT.count {
            XCTAssertEqual(referenceParityLUT[i], generatedParityLUT[i])
        }
    }

    func testParityGenerationDWord() throws {
        [
            (dword: DWord(0b11000010_10010110_11100001_10000001), expect: DWord(0)), // 13 bits
            (dword: DWord(0b10110011_00111101_11110000_10111010), expect: DWord(0)), // 19 bits
            (dword: DWord(0b10010100_01000110_10011110_11111100), expect: DWord(0)), // 17 bits
            (dword: DWord(0b11111100_10001010_01110000_01101001), expect: DWord(4)), // 14 bits
            (dword: DWord(0b10101100_10101000_01001010_00011011), expect: DWord(4)), // 14 bits
            (dword: DWord(0b10000100_00011111_01100110_10110101), expect: DWord(4)), // 18 bits
            (dword: DWord(0b10111111_10101101_00000010_01011101), expect: DWord(4)), // 18 bits
            (dword: DWord(0b10000000_01011001_01010101_01001011), expect: DWord(0)), // 13 bits
            (dword: DWord(0b11010110_00010111_00001000_10000100), expect: DWord(4)), // 12 bits
            (dword: DWord(0b10101001_10000010_00001100_10011000), expect: DWord(0)), // 11 bits
            (dword: DWord(0b11111010_10100010_11010100_11010001), expect: DWord(0)), // 17 bits
            (dword: DWord(0b10111000_00000000_10000010_01101101), expect: DWord(0)), // 11 bits
            (dword: DWord(0b11000111_01100111_10111101_11000011), expect: DWord(4)), // 20 bits
            (dword: DWord(0b11110001_11000101_01000010_01100111), expect: DWord(4)), // 16 bits
            (dword: DWord(0b11101010_10011011_01101101_11100010), expect: DWord(0)), // 19 bits
            (dword: DWord(0b11100100_11100011_01001100_00100001), expect: DWord(4)), // 14 bits
        ].forEach { testCase in
            tearDown()
            setUp()

            let parity = testCase.dword.parity

            XCTAssertEqual(parity, testCase.expect)
        }
    }
}
