import SwiftUI

import Free86

enum FsmState: Int {
    case INT, SBM, EXC, EXS, EXI, FIN
}

extension FsmState: CustomStringConvertible {
    var description: String {
        switch self {
        case .INT:
            return "INT"  // initial state on app start
        case .SBM:
            return "SBM"  // substitute memory
        case .EXC:
            return "EXC"  // examine common register
        case .EXS:
            return "EXS"  // examine segment register
        case .EXI:
            return "EXI"  // examine EIP register
        case .FIN:
            return "FIN"  // final state on app exit
        }
    }
}

enum FsmEvent: Int {
    case INT, UME
}

extension FsmEvent: CustomStringConvertible {
    var description: String {
        switch self {
        case .INT:
            return "INT"  // initialize app
        case .UME:
            return "UME"  // update memory element
        }
    }
}

typealias FsmAction = () throws -> Void
typealias EaTable = [[FsmAction]] 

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

    private var hState = FsmHState()
    private var hEvent = FsmHEvent()

    private lazy var eaTable: EaTable = [
        /* S/E     INT         UME     */
        /* INT */ [eaIntInt], [eaReject],
        /* SBM */ [eaReject], [eaReject],
        /* EXC */ [eaReject], [eaReject],
        /* EXS */ [eaReject], [eaReject],
        /* EXI */ [eaReject], [eaReject],
        /* FIN */ [eaReject], [eaReject]
    ]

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

    private func eaIntInt() throws {
        let panels = eaParam.pop() as! Panels
        let device = eaParam.pop() as! Device

        // device.cpu.reset()

        let cs = DWord(device.cpu.segs[.CS].selector)
        let ip = device.cpu.eip
        let firstAddressAfterReset = cs << 4 + ip
        let opcodeAtFirstAddress = device.mem[firstAddressAfterReset]

        /// inspector panel
        panels.upper = firstAddressAfterReset
        panels.lower = DWord(opcodeAtFirstAddress)

        /// memory panel
        panels.scrollToMemoryAdddress = Int(ip)
    }
}
