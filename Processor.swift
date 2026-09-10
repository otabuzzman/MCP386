import SwiftUI

import Free86

@Observable
class Processor {
    enum Register {
        case EAX
        case ECX
        case EDX
        case EBX
        case ESP
        case EBP
        case ESI
        case EDI
        case EFLAGS
        case EIP
        case ES
        case CS
        case SS
        case DS
        case FS
        case GS
        case GDT
        case LDT
        case TR
        case IDT
        case CR0
        case CR2
        case CR3
        case none  // must be last
    }
    var register = [Dword](capacity: Register.none.rawValue)
}

extension Array where Element == DWord {
    public subscript (_ register: Processor.Register) -> Element {
        get {
            assert(register != .none, "fatal error")
            self[register.rawValue]
        }
        set {
            assert(register != .none, "fatal error")
            self[register.rawValue] = newValue
        }
    }
}
