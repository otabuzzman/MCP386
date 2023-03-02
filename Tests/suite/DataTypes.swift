import XCTest
@testable import i80386

final class DataTypeUnits: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testSwapWordsInDWord() throws {
        [
            (dword: DWord(0x76543210), expect: DWord(0x32107654)),
            (dword: DWord(0xFEDCBA98), expect: DWord(0xBA98FEDC)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var dword = testCase.dword
            let l = dword.lowOrderWord
            let h = dword.highOrderWord
            dword.lowOrderWord = h
            dword.highOrderWord = l

            XCTAssertEqual(dword, testCase.expect)
        }
    }

    func testSwapBytesInWord() throws {
        [
            (word: Word(0x3210), expect: Word(0x1032)),
            (word: Word(0x7654), expect: Word(0x5476)),
            (word: Word(0xBA98), expect: Word(0x98BA)),
            (word: Word(0xFEDC), expect: Word(0xDCFE)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var word = testCase.word
            let l = word.lowOrderByte
            let h = word.highOrderByte
            word.lowOrderByte = h
            word.highOrderByte = l

            XCTAssertEqual(word, testCase.expect)
        }
    }

    func testSwapBytesAndWordsInDWord() throws {
        [
            (dword: DWord(0x76543210), expect: DWord(0x10325476)),
            (dword: DWord(0xFDCBA987), expect: DWord(0x87A9CBFD)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var dword = testCase.dword
            let b0 = dword.lowOrderWord.lowOrderByte
            let b1 = dword.lowOrderWord.highOrderByte
            let b2 = dword.highOrderWord.lowOrderByte
            let b3 = dword.highOrderWord.highOrderByte
            dword.lowOrderWord.lowOrderByte = b3
            dword.lowOrderWord.highOrderByte = b2
            dword.highOrderWord.lowOrderByte = b1
            dword.highOrderWord.highOrderByte = b0

            XCTAssertEqual(dword, testCase.expect)
        }
    }
}
