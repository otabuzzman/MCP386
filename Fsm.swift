import SwiftUI

import Free86
#if canImport(Zydis)
import Zydis
#endif

/// app-specific states
enum FsmState: Int {
    case OFF, UPM, UGR, USS, USD, UMR
}

extension FsmState: CustomStringConvertible {
    var description: String {
        switch self {
        case .OFF:
            return "OFF"  // app start state
        case .UPM:
            return "UPM"  // update memory
        case .UGR:
            return "UGR"  // update general register
        case .USS:
            return "USS"  // update segment selector
        case .USD:
            return "USD"  // update segment descriptor
        case .UMR:
            return "UMR"  // update memory management register
        }
    }
}

/// app-specific events
enum FsmEvent: Int {
    case INI, FNI, SBM, LDM, LDR, SLD, MNN, MEX, RST, NMI, INT
}

extension FsmEvent: CustomStringConvertible {
    var description: String {
        switch self {
        case .INI:
            return "INI"  // initialize app
        case .FNI:
            return "FNI"  // finish initialization
        case .SBM:
            return "SBM"  // submit
        case .LDM:
            return "LDM"  // load from memory
        case .LDR:
            return "LDR"  // load from register
        case .SLD:
            return "SLD"  // successive load from r/ m
        case .MNN:
            return "MNN"  // next instruction in memory
        case .MEX:
            return "MEX"  // execute instruction at EIP
        case .RST:
            return "RST"  // reset
        case .NMI:
            return "NMI"
        case .INT:
            return "INT"  // interrupt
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

class Fsm: ObservableObject {
#if DEBUG
    private var trace = true
#else
    private var trace = false
#endif

    typealias EaTable = [[FsmAction]]
    typealias FsmAction = () async throws -> Void

    /// app-specific event/ action table. EaTable maps an event in the current state
    /// on an action yielding another (not necessarily different) state.
    private lazy var eaTable: EaTable = [
        /* E/S     OFF       UPM       UGR       USS       USD       UMR     */
        /* INI */ [eaOffIni, eaReject, eaReject, eaReject, eaReject, eaReject],
        /* FNI */ [eaOffFni, eaReject, eaReject, eaReject, eaReject, eaReject],
        /* SBM */ [eaReject, eaUpmSbm, eaReject, eaReject, eaReject, eaReject],
        /* LDM */ [eaReject, eaUpxLdm, eaUpxLdm, eaUpxLdm, eaUpxLdm, eaUpxLdm],
        /* LDR */ [eaReject, eaUpxLdr, eaUpxLdr, eaUpxLdr, eaUpxLdr, eaUpxLdr],
        /* SLD */ [eaReject, eaReject, eaReject, eaUpxLdr, eaUsdSld, eaReject],
        /* MNN */ [eaReject, eaUpxMnn, eaUpxMnn, eaUpxMnn, eaUpxMnn, eaUpxMnn],
        /* MEX */ [eaReject, eaUpxMex, eaUpxMex, eaUpxMex, eaUpxMex, eaUpxMex],
        /* RST */ [eaReject, eaUpxRst, eaUpxRst, eaUpxRst, eaUpxRst, eaUpxRst],
        /* NMI */ [eaReject, eaUpxNmi, eaUpxNmi, eaUpxNmi, eaUpxNmi, eaUpxNmi],
        /* INT */ [eaReject, eaUpxInt, eaUpxInt, eaUpxInt, eaUpxInt, eaUpxInt]
    ]

    private var hState = FsmHState()
    private var hEvent = FsmHEvent()
    private var eaParam = EaParam()

    init(startWithState state: FsmState) {
        hState.push(state)
    }

    func push(parameter: Any) { eaParam.push(parameter) }
    @discardableResult func pop() -> Any { eaParam.pop() }

    func transition(event: FsmEvent) async throws {
        let state = (hState.peek() as! FsmState)
        let s = state.rawValue
        let e = event.rawValue

        if trace {
            print("\(state) state received \(event) event : ", terminator: "")
        }

        self.hEvent.push(event)
        try await eaTable[e][s]()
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

    private func eaReject() async throws {
        if trace {
            print("rejected : ", terminator: "")
        }

        update(withState: hState.peek() as! FsmState)
        throw FsmError.unexpectedFsmEvent
    }

    /// app-specific actions
    private func eaUpxInt() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        let id = Byte(panels.lower & 0xff)
        try await device.cpu.INTR.trigger(id)

        /// memory panel
        panels.event = false

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUpxNmi() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        try await device.cpu.NMI.trigger(true)

        /// memory panel
        panels.event = false

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUpxRst() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        try await device.cpu.RESET.trigger(true)

        /// registers panel
        panels.exception = Interrupt(0)

        /// memory panel
        panels.reset = true
        panels.event = false
        panels.error = false

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUpxMex() async throws {
        let cycles = eaParam.pop() as! QWord
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        if cycles > 1000 {  // 1M cycles requested
            panels.isExecuting = true
        }

        do {
            try await device.cpu.fetchDecodeExecute(cycles: cycles)
            panels.event = device.cpu.halted  // .endOnHalt
        } catch let exception as Interrupt {
            panels.exception = exception
        } catch let event as Free86<CustomIO<DWord, DWord>>.Event {
            switch event {
            case .tripleFault:
                panels.error = true
            case .endOnReset:
                panels.reset = false
            }
        }

        if cycles > 1000 {  // 1M cycles requested
            /// give UI time to update in case fewer cycles executed than 1M
            try? await Task.sleep(nanoseconds: 50_000_000)
            panels.isExecuting = false
        }

        /// registers panel
        updateRegistersPanel()

        /// mnemonic panel
        let address = try translate(segment: panels.cs, offset: panels.eip)
        panels.instruction = disassemble(address: address)

        /// memory panel
        if !panels.visibleMemoryDWords.contains(Int(address + 4) / 4) {
            panels.scrollToMemoryAddress = Int(address) - 4
        }

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUpxMnn() async throws {
        let panels = eaParam.peek() as! Panels

        /// registers panel
        let address = panels.instruction.address + DWord(panels.instruction.length)
        panels.instruction = disassemble(address: address)

        /// memory panel
        if !panels.visibleMemoryDWords.contains(Int(address + 4) / 4) {
            panels.scrollToMemoryAddress = Int(address) - 4
        } else {
            /// force list view refresh by scroll position update without visible effect.
            /// scroll positions are byte addresses aligned to dwords through masking.
            /// therefore, consecutive increments modulo-4 have no effect on the
            /// scroll position, while each one changes the observable's state, thus
            /// forcing a list refresh after each byte update.
            let dWordMemoryAddress = panels.scrollToMemoryAddress & ~3
            let incrementModuloFour = (panels.scrollToMemoryAddress + 1) & 3
            panels.scrollToMemoryAddress = dWordMemoryAddress | incrementModuloFour
        }

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUprSbm() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        switch panels.selectedRegisterField {
        case .EAX, .ECX, .EDX, .EBX, .ESP, .EBP, .ESI, .EDI:
            break
        case .ES, .CS, .SS, .DS, .FS, .GS:
            break
        case .GDT:
            break
        case .LDT:
            break
        case .TR:
            break
        case .IDT:
            break
        default:
            break  // exhaustive
        }

        update(withState: hState.peek() as! FsmState)
    }

    private func eaUsdSld() async throws {
        let panels = eaParam.peek() as! Panels

        /// inspector panel
        panels.selectedInspectorField = nil
        panels.upperDisabled = true
        panels.lowerBitLabel = Constant.bitLabelSelector
        panels.lowerBitGroupLabel = Constant.bitGroupLabelSelector
        panels.lowerInputDigits = 4

        switch panels.selectedRegisterField {
        case .ES:
            panels.lower = DWord(panels.es.selector)
        case .CS:
            panels.lower = DWord(panels.cs.selector)
        case .SS:
            panels.lower = DWord(panels.ss.selector)
        case .DS:
            panels.lower = DWord(panels.ds.selector)
        case .FS:
            panels.lower = DWord(panels.fs.selector)
        case .GS:
            panels.lower = DWord(panels.gs.selector)
        case .LDT:
            panels.lower = DWord(panels.ldt.selector)
        case .TR:
            panels.lower = DWord(panels.tr.selector)
        default:
            break  // exhaustive
        }

        update(withState: .USS)
    }

    private func eaUpxLdr() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        var newState = FsmState.UGR

        /// inspector panel
        panels.selectedInspectorField = nil
        panels.upperBitLabel = nil
        panels.upperBitGroupLabel = []
        panels.upperDisabled = true
        panels.upperInputDigits = 8
        panels.lowerBitLabel = nil
        panels.lowerBitGroupLabel = []
        panels.lowerDisabled = false
        panels.lowerInputDigits = 8

        /// memory panel
        panels.selectedMemoryAddress = nil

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
        case .EIP:
            /// registers panel
            panels.selectedRegisterField = nil
            /// inspector panel
            panels.selectedInspectorField = nil
            panels.upperDisabled = true
            panels.upperBitLabel = nil
            panels.upperBitGroupLabel = Constant.bitGroupLabelMemoryAddress
            let address = try translate(segment: panels.cs, offset: panels.eip)
            panels.upper = address
            panels.upperInputDigits = 8
            panels.lowerDisabled = false
            panels.lowerBitLabel = nil
            panels.lowerBitGroupLabel = Constant.bitGroupLabelMemoryElement
            panels.lower = DWord(device.mem[address])
            panels.lowerInputDigits = 2  // update memory (UPM) is byte-wise
            /// mnemonic panel
            panels.instruction = disassemble(address: address)
            /// memory panel
            panels.selectedMemoryAddress = address
            panels.scrollToMemoryAddress = Int(address) - 4
            newState = .UPM
        case .ES:
            panels.upperDisabled = false
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.es.shadow.upper
            panels.lower = panels.es.shadow.lower
            newState = .USD
        case .CS:
            panels.upperDisabled = false
            panels.upperBitLabel = Constant.bitLabelCodeSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.cs.shadow.upper
            panels.lower = panels.cs.shadow.lower
            newState = .USD
        case .SS:
            panels.upperDisabled = false
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.ss.shadow.upper
            panels.lower = panels.ss.shadow.lower
            newState = .USD
        case .DS:
            panels.upperDisabled = false
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.ds.shadow.upper
            panels.lower = panels.ds.shadow.lower
            newState = .USD
        case .FS:
            panels.upperDisabled = false
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upper = panels.fs.shadow.upper
            panels.lower = panels.fs.shadow.lower
            newState = .USD
        case .GS:
            panels.upperDisabled = false
            panels.upperBitLabel = Constant.bitLabelDataSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.gs.shadow.upper
            panels.lower = panels.gs.shadow.lower
            newState = .USD
        case .IDT:
            panels.upperDisabled = false
            panels.upperInputDigits = 4
            panels.upperBitGroupLabel = Constant.bitGroupLabelTableRegisterUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelTableRegisterLower
            panels.upper = panels.idt.shadow.limit
            panels.lower = panels.idt.shadow.base
            newState = .UMR
        case .GDT:
            panels.upperDisabled = false
            panels.upperInputDigits = 4
            panels.upperBitGroupLabel = Constant.bitGroupLabelTableRegisterUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelTableRegisterLower
            panels.upper = panels.gdt.shadow.limit
            panels.lower = panels.gdt.shadow.base
            newState = .UMR
        case .LDT:
            panels.upperDisabled = false
            let upper = panels.ldt.shadow.upper
            let lower = panels.ldt.shadow.lower
            panels.upperBitLabel = Constant.bitLabelSystemSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = upper
            panels.lower = lower
            newState = .USD
        case .TR:
            panels.upperDisabled = false
            panels.upperBitLabel = Constant.bitLabelSystemSegmentDescriptor
            panels.upperBitGroupLabel = Constant.bitGroupLabelDescriptorUpper
            panels.lowerBitGroupLabel = Constant.bitGroupLabelDescriptorLower
            panels.upper = panels.tr.shadow.upper
            panels.lower = panels.tr.shadow.lower
            newState = .USD
        default:
            break  // exhaustive
        }

        update(withState: newState)
    }

    private func eaUpxLdm() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        /// registers panel
        panels.selectedRegisterField = nil

        /// inspector panel
        panels.selectedInspectorField = nil
        panels.upperDisabled = true
        panels.upperBitLabel = nil
        panels.upperBitGroupLabel = Constant.bitGroupLabelMemoryAddress
        panels.upper = panels.selectedMemoryAddress ?? 0xDEADC0DE
        panels.upperInputDigits = 8
        panels.lowerDisabled = false
        panels.lowerBitLabel = nil
        panels.lowerBitGroupLabel = Constant.bitGroupLabelMemoryElement
        panels.lower = DWord(device.mem[panels.upper])
        panels.lowerInputDigits = 2  // update memory (UPM) is byte-wise

        update(withState: .UPM)
    }

    private func eaUpmSbm() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        device.mem[panels.upper] = Byte(panels.lower)

        /// inspector panel
        panels.upper = panels.upper + 1
        panels.lower = DWord(device.mem[panels.upper])

        /// memory panel
        if !panels.visibleMemoryDWords.contains(Int(panels.upper + 4) / 4) {
            panels.scrollToMemoryAddress = Int(panels.upper) - 4
        } else {
            /// force list view refresh by scroll position update without visible effect.
            /// scroll positions are byte addresses aligned to dwords through masking.
            /// therefore, consecutive increments modulo-4 have no effect on the
            /// scroll position, while each one changes the observable's state, thus
            /// forcing a list refresh after each byte update.
            let dWordMemoryAddress = panels.scrollToMemoryAddress & ~3
            let incrementModuloFour = (panels.scrollToMemoryAddress + 1) & 3
            panels.scrollToMemoryAddress = dWordMemoryAddress | incrementModuloFour
        }
        panels.selectedMemoryAddress = panels.upper

        update(withState: .UPM)
    }

    private func eaOffFni() async throws {
        let firstAddressAfterReset = eaParam.pop() as! DWord
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        /// inspector panel
        panels.selectedInspectorField = nil
        panels.upperDisabled = true
        panels.upperBitLabel = nil
        panels.upperBitGroupLabel = Constant.bitGroupLabelMemoryAddress
        panels.upper = firstAddressAfterReset
        panels.upperInputDigits = 8
        panels.lowerDisabled = false
        panels.lowerBitLabel = nil
        panels.lowerBitGroupLabel = Constant.bitGroupLabelMemoryElement
        panels.lower = DWord(device.mem[firstAddressAfterReset])
        panels.lowerInputDigits = 2  // update memory (UPM) is byte-wise

        /// mnemonic panel
        panels.instruction = disassemble(address: firstAddressAfterReset)

        /// memory panel
        panels.selectedMemoryAddress = firstAddressAfterReset
        panels.scrollToMemoryAddress = Int(firstAddressAfterReset) - 4

        update(withState: .UPM)
    }

    private func eaOffIni() async throws {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        device.cpu.reset()

        /// load sample machine code program
        try device.mem.load("bootstrap.bin",  at: 0x000f0000)

        /// registers panel
        updateRegistersPanel()

        /// add instruction pointer to state for next event
        eaParam.push(try translate(segment: panels.cs, offset: panels.eip))

        update(withState: .OFF)
    }
    /// end of app-specific actions
}

extension Fsm {
    func translate(segment: SegmentRegister, offset: DWord) throws -> DWord {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        var address: DWord
        if device.cpu.is32Bit {
            address = segment.shadow.base + panels.eip
            if device.cpu.cr0.isPagingEnabled {
                address = try translate(linear: address)
            }
        } else {  // is16Bit
            address = DWord(panels.cs.selector) << 4 + panels.eip
        }
        return address
    }

    func translate(linear: DWord) throws -> DWord {
        let device = eaParam.peek(.lastButOne) as! Device

        return try device.cpu.tlbLookup(linear: linear, writable: false)
    }

    func disassemble(address: DWord) -> Instruction {
        #if canImport(Zydis)
        let device = eaParam.peek(.lastButOne) as! Device

        let mode = device.cpu.is32Bit ?
            ZYDIS_MACHINE_MODE_LONG_COMPAT_32 :
            ZYDIS_MACHINE_MODE_REAL_16
        var bytes = [ZyanU8](repeating: 0, count: 0x20).enumerated().map { offset, _ in
            device.mem[Int(address + DWord(offset))]
        }
        var instruction = ZydisDisassembledInstruction()
        let zyan_status = ZydisDisassembleIntel(
            mode,
            ZyanU64(address),
            &bytes,
            bytes.count,
            &instruction
        ) & 0x80000000 == 0
        return zyan_status ? (address, instruction.mnemonic, Int(instruction.info.length)) : (0, "inv", 1)
        #else
        return (address, "n/a", 1)
        #endif  // canImport(Zydis)
    }
}

extension Free86 {
    var is16Bit: Bool {
        cr0.isRealOrV86Mode || !is32Bit
    }
    var is32Bit: Bool {
        cr0.isProtectedMode && segs[.CS].shadow.isFlagRaised(.D)
    }
}

extension Fsm {
    func updateRegistersPanel(field: RegistersPanel.Field? = nil) {
        let panels = eaParam.peek() as! Panels
        let device = eaParam.peek(.lastButOne) as! Device

        if let register = field {
            switch register {
            case .EAX:
                panels.eax = device.cpu.regs[.EAX]
            case .ECX:
                panels.ecx = device.cpu.regs[.ECX]
            case .EDX:
                panels.edx = device.cpu.regs[.EDX]
            case .EBX:
                panels.ebx = device.cpu.regs[.EBX]
            case .ESP:
                panels.esp = device.cpu.regs[.ESP]
            case .EBP:
                panels.ebp = device.cpu.regs[.EBP]
            case .ESI:
                panels.esi = device.cpu.regs[.ESI]
            case .EDI:
                panels.edi = device.cpu.regs[.EDI]
            case .EFLAGS:
                panels.eflags = device.cpu.compileEflags()
            case .EIP:
                panels.eip = device.cpu.eip
            case .ES:
                panels.es = device.cpu.segs[.ES]
            case .CS:
                panels.cs = device.cpu.segs[.CS]
            case .SS:
                panels.ss = device.cpu.segs[.SS]
            case .DS:
                panels.ds = device.cpu.segs[.DS]
            case .FS:
                panels.fs = device.cpu.segs[.FS]
            case .GS:
                panels.gs = device.cpu.segs[.GS]
            case .GDT:
                panels.gdt = device.cpu.gdt
            case .LDT:
                panels.ldt = device.cpu.ldt
            case .TR:
                panels.tr = device.cpu.tr
            case .IDT:
                panels.idt = device.cpu.idt
            case .CR0:
                panels.cr0 = device.cpu.cr0
            case .CR2:
                panels.cr2 = device.cpu.cr2
            case .CR3:
                panels.cr3 = device.cpu.cr3
            }
        } else {
            for field in RegistersPanel.Field.allCases {
                updateRegistersPanel(field: field)
            }
        }
    }
}
