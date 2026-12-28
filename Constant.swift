import SwiftUI

struct Constant {
    static let bitLabelPageTableEntry: [Int: String] = [
        0: "P",
        1: "RW",
        2: "US",
        5: "A",
        6: "D",
        ]
    static let bitLabelSelector: [Int: String] = [
        2: "TI",
        ]
    static let bitLabelExtendedFlagsRegister: [Int: String] = [
        0: "CF",
        2: "PF",
        4: "AF",
        6: "ZF",
        7: "SF",
        8: "TF",
        9: "IF",
        10: "DF",
        11: "OF",
        14: "NT",
        16: "RF",
        17: "VM",
        ]
    static let bitLabelCR0: [Int: String] = [
        0: "PE",
        1: "MP",
        2: "EM",
        3: "TS",
        4: "ET",
        31: "PG",
        ]
    static let bitLabelCodeSegmentDescriptor: [Int: String] = [
        8: "A",
        9: "R",
        10: "C",
        12: "S",
        15: "P",
        22: "D",
        23: "G",
        ]
    static let bitLabelDataSegmentDescriptor: [Int: String] = [
        8: "A",
        9: "W",
        10: "E",
        12: "S",
        15: "P",
        22: "D",
        23: "G",
        ]
    static let bitLabelSystemSegmentDescriptor: [Int: String] = [
        12: "S",
        15: "P",
        22: "D",
        23: "G",
        ]
    static let bitGroupLabelEAX: [(Int, String)] = [(32, "EAX")]
    static let bitGroupLabelECX: [(Int, String)] = [(32, "ECX")]
    static let bitGroupLabelEDX: [(Int, String)] = [(32, "EDX")]
    static let bitGroupLabelEBX: [(Int, String)] = [(32, "EBX")]
    static let bitGroupLabelESP: [(Int, String)] = [(32, "ESP")]
    static let bitGroupLabelEBP: [(Int, String)] = [(32, "EBP")]
    static let bitGroupLabelESI: [(Int, String)] = [(32, "ESI")]
    static let bitGroupLabelEDI: [(Int, String)] = [(32, "EDI")]

    static let bitGroupLabelCR0: [(Int, String)] = [(32, "CR0")]

    static let bitGroupLabelExtendedFlagsRegister: [(Int, String)] = [(18, " "), (2, "iopl"), (12, " ")]

    static let bitGroupLabelPDE: [(Int, String)] = [(32, "PDE")]
    static let bitGroupLabelPTE: [(Int, String)] = [(32, "PTE")]
    static let bitGroupLabelPageTableEntry: [(Int, String)] = [(20, "page address"), (12, " ")]

    static let bitGroupLabelSelector: [(Int, String)] = [(16, " "), (13, "index"), (1, " "), (2, "rpl")]
    static let bitGroupLabelDescriptorUpper: [(Int, String)] = [(8, "base"), (4, " "), (4, "limit"), (1, " "), (2, "dpl"), (5, " "), (8, "base")]
    static let bitGroupLabelDescriptorLower: [(Int, String)] = [(16, "base"), (16, "limit")]

    static let bitGroupLabelTableRegisterUpper: [(Int, String)] = [(16, " "), (16, "limit")]
    static let bitGroupLabelTableRegisterLower: [(Int, String)] = [(32, "base address")]

    static let bitGroupLabelMemoryAddress: [(Int, String)] = [(32, "physical address")]
    static let bitGroupLabelMemoryElement: [(Int, String)] = [(8, " "), (16, " "), (8, "byte")]

    static let bitGroupLabelIOAddress: [(Int, String)] = [(32, "IO port address")]
    static let bitGroupLabelIOElement: [(Int, String)] = [(16, "dword"), (8, "word"), (8, "byte")]
}
