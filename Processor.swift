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
    }
    var value: DWord
}

@Observable
class Processor {
    var register = [Register](repeating: .init(value: 0), count: 23)
}

extension Array where Element == Register {
    subscript (_ register: Register.Name) -> DWord {
        get { self[register.rawValue].value }
        set { self[register.rawValue].value = newValue }
    }
}
