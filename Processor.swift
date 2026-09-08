import SwiftUI

@Observable
class Processor {
    var eflags: UInt32 = 0
    var eip: UInt32 = 0
    var esp: UInt32 = 0
    var ebp: UInt32 = 0
    var eax: UInt32 = 0
    var ecx: UInt32 = 0
    var edx: UInt32 = 0
    var ebx: UInt32 = 0
    var esi: UInt32 = 0
    var edi: UInt32 = 0
    var es: UInt16 = 0
    var cs: UInt16 = 0
    var ss: UInt16 = 0
    var ds: UInt16 = 0
    var fs: UInt16 = 0
    var gs: UInt16 = 0
    var gdt: UInt32 = 0
    var ldt: UInt32 = 0
    var tr: UInt32 = 0
    var idt: UInt32 = 0
    var cr0: UInt32 = 0
    var cr2: UInt32 = 0
    var cr3: UInt32 = 0
}
