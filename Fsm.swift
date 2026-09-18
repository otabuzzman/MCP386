enum FsmState: Int {
    case SBM
}

extension FsmState: Identifiable {
    var id: Int { rawValue }
}

extension FsmState: CustomStringConvertible {
    var description: String {
        switch self {
        case .SBM:
            return "substitute memory (SBM)"
        }
    }
}
