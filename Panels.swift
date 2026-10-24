import SwiftUI

import Free86

@Observable
class Panels {
    /// registers panel
    var selectedRegister: RegistersPanel.Field?
    /// general registers
    var eax: DWord = 0
    var ecx: DWord = 0
    var edx: DWord = 0
    var ebx: DWord = 0
    var esp: DWord = 0
    var ebp: DWord = 0
    var esi: DWord = 0
    var edi: DWord = 0
    /// flags registers
    var eflags = ExtendedFlagsRegister(0)
    /// instruction pointer
    var eip = LinearAddress(0)
    /// segment registers
    var es: Word = 0
    var cs: Word = 0
    var ss: Word = 0
    var ds: Word = 0
    var fs: Word = 0
    var gs: Word = 0
    /// descriptor table registers
    var gdt: Word = 0
    var ldt: Word = 0
    var tr: Word = 0
    var idt: Word = 0
    /// control registers
    var cr0 = CR0(0)
    var cr2 = LinearAddress(0)
    var cr3 = CR3(0)

    /// inspector panel
    var selectedInspectorField: InspectorPanel.Field?
    var upper: DWord = 0
    var lower: DWord = 0
    var numberOfInputDigits = 8  // DWord

    /// mnemonic panel
    var instructionAddress: DWord = 0
    var instruction: Instruction = ("", 0)

    /// memory panel
    var selectedMemoryAddress: DWord?
    var scrollToMemoryAddress = 0
    var visibleMemoryDWords = 0..<1
}
