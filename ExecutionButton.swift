import SwiftUI

enum ExecutionCount: Int, Identifiable, CaseIterable {
    case one = 1
    case ten = 10
    case hundred = 100
    case kilo = 1000
    case mega = 1000000
    /// Identifiable
    var id: Int { rawValue }

    var label: String {
        switch self {
        case .one:
            return "1"
        case .ten:
            return "10"
        case .hundred:
            return "100"
        case .kilo:
            return "1000"
        case .mega:
            return "1M"
        }
    }
}

struct ExecutionButton: View {
    var action: (Int) -> Void

    @AppStorage("lastExecutionCount") private var executionCount: ExecutionCount = .one

    var body: some View {
        Menu {
            Picker("instruction cycles", selection: $executionCount) {
                ForEach(ExecutionCount.allCases) { count in
                    Text(count.label)
                        .tag(count)
                }
            }
            .pickerStyle(.palette)
        } label: {
            Image(systemName: "forward.frame")
        } primaryAction: {
            action(executionCount.rawValue)
        }
    }
}

#Preview {
    ExecutionButton(
        action: { _ in },
    )
}
