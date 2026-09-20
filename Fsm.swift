import SwiftUI

enum FsmState: Int {
    case SBM, EXC, EXS, EXI
}

extension FsmState: CustomStringConvertible {
    var description: String {
        switch self {
        case .SBM:
            return "SBM"  // substitute memory
        case .EXC:
            return "EXC"  // examine common register
        case .EXS:
            return "EXS"  // examine segment register
        case .EXI:
            return "EXI"  // examine EIP register
        }
    }
}

enum FsmEvent: Int {
    case UME
}

extension FsmEvent: CustomStringConvertible {
    var description: String {
        switch self {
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
        /* S/E     UME     */
        /* SBM */ [eaReject],
        /* EXC */ [eaReject],
        /* EXS */ [eaReject],
        /* EXI */ [eaReject]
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

    private func eaReject() throws {
        if trace {
            print("rejected : ", terminator: "")
        }

        update(withState: hState.peek() as! FsmState)
        throw FsmError.unexpectedFsmEvent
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
}
