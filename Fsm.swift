import SwiftUI

import Free86

/// app-specific states
enum FsmState: Int {
    case OFF, UPM, EXC, EXS, EXI
}

extension FsmState: CustomStringConvertible {
    var description: String {
        switch self {
        case .OFF:
            return "OFF"  // app start and finish state
        case .UPM:
            return "UPM"  // update memory
        case .EXC:
            return "EXC"  // examine common register
        case .EXS:
            return "EXS"  // examine segment register
        case .EXI:
            return "EXI"  // examine EIP register
        }
    }
}

/// app-specific events
enum FsmEvent: Int {
    case INT, UPM
}

extension FsmEvent: CustomStringConvertible {
    var description: String {
        switch self {
        case .INT:
            return "INT"  // initialize app
        case .UPM:
            return "UPM"  // update memory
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
    typealias FsmAction = () throws -> Void

    /// app-specific event/ action table. EaTable maps an event in the current state
    /// on an action yielding another (not necessarily different) state.
    private lazy var eaTable: EaTable = [
        /* S/E     INT         UPM     */
        /* OFF */ [eaOffInt, eaReject],
        /* UPM */ [eaReject, eaUpmUpm],
        /* EXC */ [eaReject, eaReject],
        /* EXS */ [eaReject, eaReject],
        /* EXI */ [eaReject, eaReject],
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
    private func eaOffInt() throws {
        let panels = eaParam.pop() as! Panels
        let device = eaParam.pop() as! Device

        device.cpu.reset()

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
        panels.numberOfInputDigits = 2  // update memory (UPM) is byte-wise

        /// memory panel
        panels.scrollToMemoryAddress = Int(firstAddressAfterReset)
        panels.selectedMemoryAddress = firstAddressAfterReset

        update(withState: .UPM)
    }

    private func eaUpmUpm() throws {
        let panels = eaParam.pop() as! Panels
        let device = eaParam.pop() as! Device

        device.mem[panels.upper] = Byte(panels.lower)

        /// inspector panel
        panels.upper = panels.upper + 1
        panels.lower = DWord(device.mem[panels.upper])

        /// memory panel
        panels.selectedMemoryAddress = panels.upper

        update(withState: .UPM)
    }
    /// end of app-specific actions
}
