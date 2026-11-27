import SwiftUI

struct Constant {
    static let bitLabelPageTableEntry: [Int: String] = [
        0: "P",
        1: "RW",
        2: "US",
        5: "A",
        6: "D",
        12: "pa",  // 12-31
        ]
    static let bitLabelSelector: [Int: String] = [
        0: "r",
        1: "r",
        2: "TI",
        3: "i",  // 3-15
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
        11: "t",
        12: "S",
        13: "d",
        14: "d",
        15: "P",
        16: "l",
        17: "l",
        18: "l",
        19: "l",
        22: "D",
        23: "G",
        ]
    static let bitLabelDataSegmentDescriptor: [Int: String] = [
        8: "A",
        9: "W",
        10: "E",
        11: "t",
        12: "S",
        13: "d",
        14: "d",
        15: "P",
        16: "l",
        17: "l",
        18: "l",
        19: "l",
        22: "D",
        23: "G",
        ]
    static let bitLabelSystemSegmentDescriptor: [Int: String] = [
        8: "t",
        9: "t",
        10: "t",
        11: "t",
        12: "S",
        13: "d",
        14: "d",
        15: "P",
        16: "l",
        17: "l",
        18: "l",
        19: "l",
        22: "D",
        23: "G",
        ]
    static let bitGroupLabelEAX: [String] = ["EAX"]
    static let bitGroupLabelECX: [String] = ["ECX"]
    static let bitGroupLabelEDX: [String] = ["EDX"]
    static let bitGroupLabelEBX: [String] = ["EBX"]
    static let bitGroupLabelESP: [String] = ["ESP"]
    static let bitGroupLabelEBP: [String] = ["EBP"]
    static let bitGroupLabelESI: [String] = ["ESI"]
    static let bitGroupLabelEDI: [String] = ["EDI"]
    static let bitGroupLabelDescriptorUpper: [String] = ["base", " ", "base"]
    static let bitGroupLabelDescriptorLower: [String] = ["base", "limit"]
    static let bitGroupLabelTableRegisterUpper: [String] = [" ", "limit"]
    static let bitGroupLabelTableRegisterLower: [String] = ["base address"]
    static let bitGroupLabelMemoryAddress: [String] = ["physical address"]
    static let bitGroupLabelMemoryElement: [String] = [" ", " ", "byte"]
    static let bitGroupLabelPageTableEntry: [String] = ["PTE"]
    static let bitGroupLabelPageDirectoryEntry: [String] = ["PDE"]
}
