import SwiftUI

import Free86

struct Register {
    enum Name: Int {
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
    var value: DWord
}

@Observable
class Processor {
    var register = [Register](repeating: .init(value: 0), count: Register.Name.none.rawValue)
}

extension Array where Element == Register {
    subscript (_ register: Register.Name) -> DWord {
        get {
            assert(register != .none, "fatal error")
            return self[register.rawValue].value
        }
        set {
            assert(register != .none, "fatal error")
            self[register.rawValue].value = newValue
        }
    }
}
