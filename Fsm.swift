import SwiftUI

import Free86

/// app-specific states
enum FsmState: Int {
    case OFF, UPM, UPR
}

extension FsmState: CustomStringConvertible {
    var description: String {
        switch self {
        case .OFF:
            return "OFF"  // app start state
        case .UPM:
            return "UPM"  // update memory
        case .UPR:
            return "UPR"  // update register
        }
    }
}

/// app-specific events
enum FsmEvent: Int {
    case INT, FNT, SBU, SBL, LDM, LDR, MNN, MEX
}

extension FsmEvent: CustomStringConvertible {
    var description: String {
        switch self {
        case .INT:
            return "INT"  // initialize app
        case .FNT:
            return "FNT"  // finish initialization
        case .SBU:
            return "SBU"  // submit upper
        case .SBL:
            return "SBL"  // submit lower
        case .LDM:
            return "LDM"  // load from memory
        case .LDR:
            return "LDR"  // load from register
        case .MNN:
            return "MNN"  // next instruction in memory
        case .MEX:
            return "MEX"  // execute instruction at EIP
        }
    }
}

struct FsmHState: Stack {
    var stack = [Any]()
}

struct FsmHEvent: Stack {
    var stack = [Any]()
}

class EaParam: Stack {
    var stack = [Any]()
}

public enum FsmError: Error {
    case unexpectedError
    case unexpectedFsmState
    case unexpectedFsmEvent
}

extension FsmError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .unexpectedError:
            return NSLocalizedString("unexpected error", comment: "")
        case .unexpectedFsmState:
            return NSLocalizedString("unexpected FSM state", comment: "")
        case .unexpectedFsmEvent:
            return NSLocalizedString("unexpected FSM event", comment: "")
        }
    }
}

@MainActor
class Fsm: ObservableObject {
#if DEBUG
    private var trace = true
#else
    private var trace = false
#endif

    typealias EaTable = [[FsmAction]]
    typealias FsmAction = () throws -> Void

    /// app-specific event/ action table. EaTable maps an event in the current state
    /// on an action yielding another (not necessarily different) state.
    private lazy var eaTable: EaTable = [
        /* S/E     INT       FNT       SBU       SBL       LDM       LDR       MNN       MEX     */
        /* OFF */ [eaOffInt, eaOffFnt, eaReject, eaReject, eaReject, eaReject, eaReject, eaReject],
        /* UPM */ [eaReject, eaReject, eaReject, eaUpmSbl, eaUpxLdm, eaUpxLdr, eaUpxMnn, eaUpxMex],
        /* UPR */ [eaReject, eaReject, eaReject, eaUprSbl, eaUpxLdm, eaUpxLdr, eaUpxMnn, eaUpxMex]
    ]

    private var hState = FsmHState()
    private var hEvent = FsmHEvent()
    private var eaParam = EaParam()

    init(startWithState state: FsmState) {
        hState.push(state)
    }

    func push(parameter: Any) { eaParam.push(parameter) }
    @discardableResult func pop() -> Any { eaParam.pop() }

    func transition(event: FsmEvent) throws {
        let state = (hState.peek() as! FsmState)
        let s = state.rawValue
        let e = event.rawValue

        if trace {
            print("\(state) state received \(event) event : ", terminator: "")
        }

        self.hEvent.push(event)
        try eaTable[s][e]()
    }

    private func update(withState state: FsmState, noHistory: Bool = true) {
        if noHistory {
            hState.pop()
            hEvent.pop()
        }

        hState.push(state)

        if trace {
            print("new state \(state) (S/E history \(hState.count)/\(hEvent.count), parameter \(eaParam.count))")
        }
    }

    private func eaReject() throws {
        if trace {
            print("rejected : ", terminator: "")
        }

        update(withState: hState.peek() as! FsmState)
        throw FsmError.unexpectedFsmEvent
    }

    /// app-specific actions
    private func eaUpxMex() throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        /// registers panel
        try Task.synchronous { try await execute(panels, device) }
        updateRegistersPanel(panels, device)

        var address: DWord
        if device.cpu.is32Bit {
            address = panels.cs.shadow.base + panels.eip
            if device.cpu.cr0.isPagingEnabled {
                do {
                    address = try device.cpu.tlbLookup(linear: address, writable: false)
                } catch {
                    throw error
                }
            }
        } else {  // is16Bit
            address = DWord(panels.cs.selector) << 4 + panels.eip
        }

        /// mnemonic panel
        panels.instruction = disassemble(address: address, panels, device)

        /// memory panel
        if !panels.visibleMemoryDWords.contains(Int(address + 4) / 4) {
            panels.scrollToMemoryAddress = Int(address)
        }

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUpxMnn() throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        /// registers panel
        let address = panels.instruction.address + DWord(panels.instruction.length)
        panels.instruction = disassemble(address: address, panels, device)

        /// memory panel
        if !panels.visibleMemoryDWords.contains(Int(address + 4) / 4) {
            panels.scrollToMemoryAddress = Int(address)
        }

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUprSbl() throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        switch panels.selectedRegisterField {
        case .EAX, .ECX, .EDX, .EBX, .ESP, .EBP, .ESI, .EDI:
            break
        case .ES, .CS, .SS, .DS, .FS, .GS:
            break
        case .EIP:
            break
        case .GDT:
            break
        case .LDT:
            break
        case .TR:
            break
        case .IDT:
            break
        case .CR0:
            break
        case .CR2:
            break
        case .CR3:
            break
        default:
            break  // exhaustive
        }

        update(withState: .UPR)
    }

    private func eaUpxLdr() throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        /// registers panel
        panels.selectedMemoryAddress = nil

        /// inspector panel
        panels.selectedInspectorField = nil
        panels.upperBitLabel = nil
        panels.upperBitGroupLabel = []
        panels.upperDisabled = true
        panels.lowerBitLabel = nil
        panels.lowerBitGroupLabel = []
        panels.lowerDisabled = false
        panels.numberOfInputDigits = 8

        switch panels.selectedRegisterField {
        case .EAX:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelEAX
            panels.lower = panels.eax
        case .ECX:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelECX
            panels.lower = panels.ecx
        case .EDX:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelEDX
            panels.lower = panels.edx
        case .EBX:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelEBX
            panels.lower = panels.ebx
        case .ESP:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelESP
            panels.lower = panels.esp
        case .EBP:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelEBP
            panels.lower = panels.ebp
        case .ESI:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelESI
            panels.lower = panels.esi
        case .EDI:
            panels.lowerBitGroupLabel = Constant.bitGroupLabelEDI
            panels.lower = panels.edi
        case .ES:
            panels.lowerDisabled = true
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.es.shadow.upper
            panels.lower = panels.es.shadow.lower
        case .CS:
            panels.lowerDisabled = true
            panels.upperBitLabel = Constant.bitLabelCodeSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.cs.shadow.upper
            panels.lower = panels.cs.shadow.lower
        case .SS:
            panels.lowerDisabled = true
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.ss.shadow.upper
            panels.lower = panels.ss.shadow.lower
        case .DS:
            panels.lowerDisabled = true
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.ds.shadow.upper
            panels.lower = panels.ds.shadow.lower
        case .FS:
            panels.lowerDisabled = true
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upper = panels.fs.shadow.upper
            panels.lower = panels.fs.shadow.lower
        case .GS:
            panels.lowerDisabled = true
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.gs.shadow.upper
            panels.lower = panels.gs.shadow.lower
        case .EIP:
            break
        case .GDT:
            panels.lowerDisabled = true
            panels.upperBitGroupLabel = Constant.bitGroupLabelTableRegisterUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelTableRegisterLower
            panels.upper = panels.gdt.shadow.limit
            panels.lower = panels.gdt.shadow.base
        case .LDT:
            panels.lowerDisabled = true
            let upper = panels.ldt.shadow.upper
            let lower = panels.ldt.shadow.lower
            let type = SegmentDescriptor(upper, lower).isDataSegment
            panels.upperBitLabel = type ? Constant.bitLabelDataSegmentDescriptor : Constant.bitLabelCodeSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = upper
            panels.lower = lower
        case .TR:
            panels.lowerDisabled = true
            panels.upperBitLabel = Constant.bitLabelSystemSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.tr.shadow.upper
            panels.lower = panels.tr.shadow.lower
        case .IDT:
            panels.lowerDisabled = true
            panels.upperBitGroupLabel = Constant.bitGroupLabelTableRegisterUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelTableRegisterLower
            panels.upper = panels.idt.shadow.limit
            panels.lower = panels.idt.shadow.base
        case .CR0:
            break
        case .CR2:
            break
        case .CR3:
            break
        default:
            break  // exhaustive
        }

        update(withState: .UPR)
    }

    private func eaUpxLdm() throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        /// registers panel
        panels.selectedRegisterField = nil

        /// inspector panel
        panels.selectedInspectorField = nil
        panels.upperBitLabel = nil
        panels.upperBitGroupLabel = Constant.bitGroupLabelMemoryUpdate
        panels.upper = panels.selectedMemoryAddress ?? 0xDEADC0DE
        panels.lowerBitLabel = nil
        panels.lower = DWord(device.mem[panels.upper])
        panels.numberOfInputDigits = 2  // update memory (UPM) is byte-wise

        update(withState: .UPM)
    }

    private func eaUpmSbl() throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        device.mem[panels.upper] = Byte(panels.lower)

        /// inspector panel
        panels.upper = panels.upper + 1
        panels.upperBitGroupLabel = Constant.bitGroupLabelMemoryUpdate
        panels.lower = DWord(device.mem[panels.upper])

        /// memory panel
        panels.selectedMemoryAddress = panels.upper
        /// force list view refresh by scroll position update without visible effect.
        /// scroll positions are byte addresses aligned to dwords through masking.
        /// therefore, consecutive increments modulo-4 have no effect on the
        /// scroll position, while each one changes the observable's state, thus
        /// forcing a list refresh after each byte update.
        let dWordMemoryAddress = panels.scrollToMemoryAddress & ~3
        let incrementModuloFour = (panels.scrollToMemoryAddress + 1) & 3
        panels.scrollToMemoryAddress = dWordMemoryAddress | incrementModuloFour

        update(withState: .UPM)
    }

    private func eaOffFnt() throws {
        let firstAddressAfterReset = eaParam.pop() as! DWord
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        /// inspector panel
        panels.numberOfInputDigits = 2  // update memory (UPM) is byte-wise
        panels.upperDisabled = true
        panels.upperBitGroupLabel = Constant.bitGroupLabelMemoryUpdate
        panels.lowerDisabled = false

        /// memory panel
        panels.scrollToMemoryAddress = Int(firstAddressAfterReset)

        /// mnemonic panel
        panels.instruction = disassemble(address: firstAddressAfterReset, panels, device)

        update(withState: .UPM)
    }

    private func eaOffInt() throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        device.cpu.reset()

        /// registers panel
        updateRegistersPanel(panels, device)

        /// "After RESET, address lines A{31-20} are automatically asserted for instruction fetches.
        /// This fact, together with the initial values of CS:IP, causes instruction execution to begin
        /// at physical address FFFFFFF0H." (PM (1986), 10.2.3)
        ///
        /// the app treats address lines A{31-20} set to 0, and thus starts execution at FFFF0H.
        let cs = DWord(device.cpu.segs[.CS].selector)
        let ip = device.cpu.eip
        let firstAddressAfterReset = cs << 4 + ip
        let opcodeAtFirstAddress = device.mem[firstAddressAfterReset]

        /// inspector panel
        panels.upper = firstAddressAfterReset
        panels.lower = DWord(opcodeAtFirstAddress)

        /// load sample machine code program
        try device.mem.load("bootstrap.bin",  at: 0x000f0000)

        eaParam.push(firstAddressAfterReset)

        update(withState: .OFF)
    }
    /// end of app-specific actions
}

extension Free86 {
    var is16Bit: Bool {
        cr0.isRealOrV86Mode || !is32Bit
    }
    var is32Bit: Bool {
        cr0.isProtectedMode && segs[.CS].shadow.isFlagRaised(.D)
    }
}

extension SegmentDescriptor {
    init(_ upper: DWord, _ lower: DWord) {
        self.init(QWord(upper << 32) | QWord(lower))
    }
}

extension Task where Failure == Error {
    static func synchronous(priority: TaskPriority? = nil, operation: @escaping @Sendable () async throws -> Success) throws -> Success {
        let semaphore = DispatchSemaphore(value: 0)
        var result: Result<Success, Error>!

        _ = Task<Void, Never>(priority: priority) {
            do {
                let value = try await operation()
                result = .success(value)
            } catch {
                result = .failure(error)
            }
            semaphore.signal()
        }
        semaphore.wait()
        return try result.get()
    }
}
