import XCTest
@testable import i80386

final class EFLAGSConvenience: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testRaiseClearFlags() throws {
        [
            (eflags: DWord(0x00000000), flag: Flag.CF, raise: true,  expect: DWord(0b00000000_00000000_00000000_00000001)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.CF, raise: false, expect: DWord(0b11111111_11111111_11111111_11111110)),
            (eflags: DWord(0x00000000), flag: Flag.PF, raise: true,  expect: DWord(0b00000000_00000000_00000000_00000100)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.PF, raise: false, expect: DWord(0b11111111_11111111_11111111_11111011)),
            (eflags: DWord(0x00000000), flag: Flag.AF, raise: true,  expect: DWord(0b00000000_00000000_00000000_00010000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.AF, raise: false, expect: DWord(0b11111111_11111111_11111111_11101111)),
            (eflags: DWord(0x00000000), flag: Flag.ZF, raise: true,  expect: DWord(0b00000000_00000000_00000000_01000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.ZF, raise: false, expect: DWord(0b11111111_11111111_11111111_10111111)),
            (eflags: DWord(0x00000000), flag: Flag.SF, raise: true,  expect: DWord(0b00000000_00000000_00000000_10000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.SF, raise: false, expect: DWord(0b11111111_11111111_11111111_01111111)),
            (eflags: DWord(0x00000000), flag: Flag.TF, raise: true,  expect: DWord(0b00000000_00000000_00000001_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.TF, raise: false, expect: DWord(0b11111111_11111111_11111110_11111111)),
            (eflags: DWord(0x00000000), flag: Flag.IF, raise: true,  expect: DWord(0b00000000_00000000_00000010_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.IF, raise: false, expect: DWord(0b11111111_11111111_11111101_11111111)),
            (eflags: DWord(0x00000000), flag: Flag.DF, raise: true,  expect: DWord(0b00000000_00000000_00000100_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.DF, raise: false, expect: DWord(0b11111111_11111111_11111011_11111111)),
            (eflags: DWord(0x00000000), flag: Flag.OF, raise: true,  expect: DWord(0b00000000_00000000_00001000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.OF, raise: false, expect: DWord(0b11111111_11111111_11110111_11111111)),
            (eflags: DWord(0x00000000), flag: Flag.NT, raise: true,  expect: DWord(0b00000000_00000000_01000000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.NT, raise: false, expect: DWord(0b11111111_11111111_10111111_11111111)),
            (eflags: DWord(0x00000000), flag: Flag.RF, raise: true,  expect: DWord(0b00000000_00000001_00000000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.RF, raise: false, expect: DWord(0b11111111_11111110_11111111_11111111)),
            (eflags: DWord(0x00000000), flag: Flag.VM, raise: true,  expect: DWord(0b00000000_00000010_00000000_00000000)),
            (eflags: DWord(0xFFFFFFFF), flag: Flag.VM, raise: false, expect: DWord(0b11111111_11111101_11111111_11111111)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var eflags = testCase.eflags

            if testCase.raise {
                eflags.raise(testCase.flag)
            } else {
                eflags.clear(testCase.flag)
            }

            let msg = "\(testCase.raise ? "raise" : "clear") Flag.\(testCase.flag)"
            XCTAssertEqual(eflags, testCase.expect, msg)
            XCTAssertEqual(eflags.check(testCase.flag), testCase.raise, msg)
        }
    }

    func testSetFlags() throws {
        [
            (eflags: DWord(0xAA55AA55), flag: Flag.CF, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: Flag.CF, set: false, expect: DWord(0b10101010_01010101_10101010_01010100)),
            (eflags: DWord(0xAA55AA55), flag: Flag.PF, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: Flag.PF, set: false, expect: DWord(0b10101010_01010101_10101010_01010001)),
            (eflags: DWord(0xAA55AA55), flag: Flag.RF, set: true,  expect: DWord(0b10101010_01010101_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: Flag.RF, set: false, expect: DWord(0b10101010_01010100_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: Flag.VM, set: true,  expect: DWord(0b10101010_01010111_10101010_01010101)),
            (eflags: DWord(0xAA55AA55), flag: Flag.VM, set: false, expect: DWord(0b10101010_01010101_10101010_01010101)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var eflags = testCase.eflags

            if testCase.set {
                eflags.set(testCase.flag, toCorrespondingBitValueIn: testCase.flag.rawValue)
            } else {
                eflags.set(testCase.flag, toCorrespondingBitValueIn: 0)
            }

            let msg = "set Flag.\(testCase.flag) to \(testCase.set)"
            XCTAssertEqual(eflags, testCase.expect, msg)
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

    func testParityGeneration() throws {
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
}
