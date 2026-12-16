import SwiftUI

enum ExecutionCount: Int, Identifiable, CaseIterable {
    case infinite = -1
    case one = 1
    case ten = 10
    case hundred = 100
    case thousand = 1000
    /// Identifiable
    var id: Int { rawValue }

    var label: String {
        switch self {
        case .infinite:
            return "∞"
        case .one:
            return "1x"
        case .ten:
            return "10x"
        case .hundred:
            return "100x"
        case .thousand:
            return "1000x"
        }
    }

    var image: String {
        self == .infinite ? "play" : "forward.frame"
    }
}

struct ExecutionButton: View {
    var action: (Int) -> Void
    var cancel: () -> Void

    @AppStorage("lastExecutionCount") private var executionCount: ExecutionCount = .one
    @State private var isExecuting = false

    var body: some View {
        if isExecuting {
            Button {
                cancel()
                isExecuting = false
            } label: {
                Image(systemName: "stop.circle")
            }
        } else {
            Menu {
                Picker("", selection: Binding(
                    get: { executionCount },
                    set: { executionCount = $0 }
                )) {
                    ForEach(ExecutionCount.allCases) { count in
                        Text(count.label)
                            .tag(count)
                    }
                }
                .pickerStyle(.palette)
            } label: {
                Image(systemName: executionCount.image)
            } primaryAction: {
                action(executionCount.rawValue)
                isExecuting = true
            }
        }
    }
}

#Preview {
    ExecutionButton(
        action: { _ in },
        cancel: { }
    )
}
