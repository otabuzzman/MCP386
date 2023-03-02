import XCTest
@testable import i80386

final class Flags: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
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