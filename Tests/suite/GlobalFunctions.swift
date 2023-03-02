import XCTest
@testable import i80386

final class GlobalFunctions: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testParityGenerationByte() throws {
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
        for byte: Byte in 0...255 {
            generatedParityLUT.append(DWord(parityFlag(for: byte)))
        }

        for i in 0..<generatedParityLUT.count {
            XCTAssertEqual(referenceParityLUT[i], generatedParityLUT[i])
        }
    }

    func testParityGenerationWord() throws {
        [
            (word: Word(0b11100001_10000001), expect: DWord(4)), //  6 1-bits
            (word: Word(0b11110000_10111010), expect: DWord(0)), //  9 1-bits
            (word: Word(0b10011110_11111100), expect: DWord(0)), // 11 1-bits
            (word: Word(0b01110000_01101001), expect: DWord(0)), //  5 1-bits
            (word: Word(0b01001010_00011011), expect: DWord(0)), //  7 1-bits
            (word: Word(0b01100110_10110101), expect: DWord(0)), // 11 1-bits
            (word: Word(0b00000010_01011101), expect: DWord(4)), //  6 1-bits
            (word: Word(0b01010101_01001011), expect: DWord(4)), //  8 1-bits
            (word: Word(0b00001000_10000100), expect: DWord(0)), //  3 1-bits
            (word: Word(0b00001100_10011000), expect: DWord(0)), //  5 1-bits
            (word: Word(0b11010100_11010001), expect: DWord(4)), //  8 1-bits
            (word: Word(0b10000010_01101101), expect: DWord(0)), //  7 1-bits
            (word: Word(0b10111101_11000011), expect: DWord(4)), // 10 1-bits
            (word: Word(0b01000010_01100111), expect: DWord(0)), //  7 1-bits
            (word: Word(0b01101101_11100010), expect: DWord(0)), //  9 1-bits
            (word: Word(0b01001100_00100001), expect: DWord(0)), //  5 1-bits
        ].forEach { testCase in
            tearDown()
            setUp()

            let parity = parityFlag(for: testCase.word)

            XCTAssertEqual(parity, testCase.expect)
        }
    }

    func testParityGenerationDWord() throws {
        [
            (dword: DWord(0b11000010_10010110_11100001_10000001), expect: DWord(0)), // 13 1-bits
            (dword: DWord(0b10110011_00111101_11110000_10111010), expect: DWord(0)), // 19 1-bits
            (dword: DWord(0b10010100_01000110_10011110_11111100), expect: DWord(0)), // 17 1-bits
            (dword: DWord(0b11111100_10001010_01110000_01101001), expect: DWord(4)), // 14 1-bits
            (dword: DWord(0b10101100_10101000_01001010_00011011), expect: DWord(4)), // 14 1-bits
            (dword: DWord(0b10000100_00011111_01100110_10110101), expect: DWord(4)), // 18 1-bits
            (dword: DWord(0b10111111_10101101_00000010_01011101), expect: DWord(4)), // 18 1-bits
            (dword: DWord(0b10000000_01011001_01010101_01001011), expect: DWord(0)), // 13 1-bits
            (dword: DWord(0b11010110_00010111_00001000_10000100), expect: DWord(4)), // 12 1-bits
            (dword: DWord(0b10101001_10000010_00001100_10011000), expect: DWord(0)), // 11 1-bits
            (dword: DWord(0b11111010_10100010_11010100_11010001), expect: DWord(0)), // 17 1-bits
            (dword: DWord(0b10111000_00000000_10000010_01101101), expect: DWord(0)), // 11 1-bits
            (dword: DWord(0b11000111_01100111_10111101_11000011), expect: DWord(4)), // 20 1-bits
            (dword: DWord(0b11110001_11000101_01000010_01100111), expect: DWord(4)), // 16 1-bits
            (dword: DWord(0b11101010_10011011_01101101_11100010), expect: DWord(0)), // 19 1-bits
            (dword: DWord(0b11100100_11100011_01001100_00100001), expect: DWord(4)), // 14 1-bits
        ].forEach { testCase in
            tearDown()
            setUp()

            let parity = parityFlag(for: testCase.dword)

            XCTAssertEqual(parity, testCase.expect)
        }
    }

    func testParityGenerationQWord() throws {
        [
            (qword: QWord(0b11010110_00010111_00001000_10000100_11000010_10010110_11100001_10000001), expect: DWord(0)), // 25 1-bits
            (qword: QWord(0b10101001_10000010_00001100_10011000_10110011_00111101_11110000_10111010), expect: DWord(4)), // 30 1-bits
            (qword: QWord(0b11111010_10100010_11010100_11010001_10010100_01000110_10011110_11111100), expect: DWord(4)), // 34 1-bits
            (qword: QWord(0b10111000_00000000_10000010_01101101_11111100_10001010_01110000_01101001), expect: DWord(0)), // 25 1-bits
            (qword: QWord(0b11000111_01100111_10111101_11000011_10101100_10101000_01001010_00011011), expect: DWord(4)), // 34 1-bits
            (qword: QWord(0b11110001_11000101_01000010_01100111_10000100_00011111_01100110_10110101), expect: DWord(4)), // 34 1-bits
            (qword: QWord(0b11101010_10011011_01101101_11100010_10111111_10101101_00000010_01011101), expect: DWord(0)), // 37 1-bits
            (qword: QWord(0b11100100_11100011_01001100_00100001_10000000_01011001_01010101_01001011), expect: DWord(0)), // 27 1-bits
        ].forEach { testCase in
            tearDown()
            setUp()

            let parity = parityFlag(for: testCase.qword)

            XCTAssertEqual(parity, testCase.expect)
        }
    }
}
