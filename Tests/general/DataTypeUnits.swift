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
            (dword: DWord(0x76543210), expect: DWord(0x32107654)),
            (dword: DWord(0xFEDCBA98), expect: DWord(0xBA98FEDC)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var dword = testCase.dword
            let l = dword.lowWord
            let h = dword.highWord
            dword.lowWord = h
            dword.highWord = l

            XCTAssertEqual(dword, testCase.expect)
        }
    }

    func testWordUnits() throws {
        [
            (word: Word(0x3210), expect: Word(0x1032)),
            (word: Word(0x7654), expect: Word(0x5476)),
            (word: Word(0xBA98), expect: Word(0x98BA)),
            (word: Word(0xFEDC), expect: Word(0xDCFE)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var word = testCase.word
            let l = word.lowByte
            let h = word.highByte
            word.lowByte = h
            word.highByte = l

            XCTAssertEqual(word, testCase.expect)
        }
    }

    func testDWordWordUnits() throws {
        [
            (dword: DWord(0x76543210), expect: DWord(0x10325476)),
            (dword: DWord(0xFDCBA987), expect: DWord(0x87A9CBFD)),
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

            XCTAssertEqual(dword, testCase.expect)
        }
    }

    func testSignExtensionByte() throws {
        [
            (byte: Byte(0x67), expect: Word(0x0067)),
            (byte: Byte(0xA7), expect: Word(0xFFA7)),
        ].forEach { testCase in
            tearDown()
            setUp()

            let byte = testCase.byte.sext

            XCTAssertEqual(byte, testCase.expect)
        }
    }

    func testSignExtensionWord() throws {
        [
            (word: Word(0x0067), expect: DWord(0x00000067)),
            (word: Word(0xA007), expect: DWord(0xFFFFA007)),
        ].forEach { testCase in
            tearDown()
            setUp()

            let word = testCase.word.sext

            XCTAssertEqual(word, testCase.expect)
        }
    }

    func testSignExtensionDWord() throws {
        [
            (dword: DWord(0x00000067), expect: QWord(0x0000000000000067)),
            (dword: DWord(0xA0000007), expect: QWord(0xFFFFFFFFA0000007)),
        ].forEach { testCase in
            tearDown()
            setUp()

            let dword = testCase.dword.sext

            XCTAssertEqual(dword, testCase.expect)
        }
    }
}
