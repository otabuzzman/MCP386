import XCTest
@testable import i80386

final class DataTypeUnits: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testDWordUnits() throws {
        [
            (dword: DWord(0x76543210), swap: DWord(0x32107654)),
            (dword: DWord(0xFEDCBA98), swap: DWord(0xBA98FEDC)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var dword = testCase.dword
            let l = dword.lowWord
            let h = dword.highWord
            dword.lowWord = h
            dword.highWord = l

            XCTAssertEqual(dword, testCase.swap)
        }
    }

    func testWordUnits() throws {
        [
            (word: Word(0x3210), swap: Word(0x1032)),
            (word: Word(0x7654), swap: Word(0x5476)),
            (word: Word(0xBA98), swap: Word(0x98BA)),
            (word: Word(0xFEDC), swap: Word(0xDCFE)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var word = testCase.word
            let l = word.lowByte
            let h = word.highByte
            word.lowByte = h
            word.highByte = l

            XCTAssertEqual(word, testCase.swap)
        }
    }

    func testDWordWordUnits() throws {
        [
            (dword: DWord(0x76543210), swap: DWord(0x10325476)),
            (dword: DWord(0xFDCBA987), swap: DWord(0x87A9CBFD)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var dword = testCase.dword
            let b0 = dword.lowWord.lowByte
            let b1 = dword.lowWord.highByte
            let b2 = dword.highWord.lowByte
            let b3 = dword.highWord.highByte
            dword.lowWord.lowByte = b3
            dword.lowWord.highByte = b2
            dword.highWord.lowByte = b1
            dword.highWord.highByte = b0

            XCTAssertEqual(dword, testCase.swap)
        }
    }
}
