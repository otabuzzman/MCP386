import SwiftUI

import Free86

@Observable
class Panels {
    /// registers panel
    var selectedRegisterField: RegistersPanel.Field?
    /// general registers
    var eax = GeneralRegister(0)
    var ecx = GeneralRegister(0)
    var edx = GeneralRegister(0)
    var ebx = GeneralRegister(0)
    var esp = GeneralRegister(0)
    var ebp = GeneralRegister(0)
    var esi = GeneralRegister(0)
    var edi = GeneralRegister(0)
    /// flags registers
    var eflags = ExtendedFlagsRegister(0)
    /// instruction pointer
    var eip = LinearAddress(0)
    /// segment registers
    var es = SegmentRegister(0, .init(0))
    var cs = SegmentRegister(0, .init(0))
    var ss = SegmentRegister(0, .init(0))
    var ds = SegmentRegister(0, .init(0))
    var fs = SegmentRegister(0, .init(0))
    var gs = SegmentRegister(0, .init(0))
    /// memory management registers
    var gdt = SegmentRegister(0, .init(0))
    var ldt = SegmentRegister(0, .init(0))
    var tr = SegmentRegister(0, .init(0))
    var idt = SegmentRegister(0, .init(0))
    /// control registers
    var cr0 = CR0(0)
    var cr2 = LinearAddress(0)
    var cr3 = CR3(0)
    /// internal exception or fault
    var exception = Interrupt(0)

    /// inspector panel
    var selectedInspectorField: InspectorPanel.Field?
    var upper: DWord = 0
    var upperBitLabel: [Int: String]?
    var upperBitGroupLabel: [(Int, String)] = []
    var upperDisabled = true
    var upperInputDigits = 8  // DWord
    var lower: DWord = 0
    var lowerBitLabel: [Int: String]?
    var lowerBitGroupLabel: [(Int, String)] = []
    var lowerDisabled = true
    var lowerInputDigits = 8  // DWord

    /// mnemonic panel
    //var instructionAddress: DWord = 0
    var instruction: Instruction = (0, "", 0)

    /// memory panel
    var selectedMemoryAddress: DWord?
    var scrollToMemoryAddress = 0
    var visibleMemoryDWords = 0..<1
    // auxilliary CPU states
    var reset = false
    var event = false
    var error = false

    /// auxilliary UI state
    var context: Fsm.Context = .none
}
