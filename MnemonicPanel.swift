import SwiftUI

import Free86
#if canImport(Zydis)
import Zydis
#endif

typealias Instruction = (address: DWord, mnemonic: String, length: Int)

struct MnemonicPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @Environment(\.globalLayoutBucket) private var layoutBucket

    var body: some View {
        HStack {
            Button {
                Task { try? await appFsm.transition(event: .MNN) }
            } label: {
                Image(systemName: "book")  // "sdram"
                    .foregroundStyle(panels.isExecuting ? Color(.systemGray2) : Color.accentColor)
                    .font(.controlButton)
            }
            HStack {
                Text(panels.instruction.mnemonic)
                    .font(.mnemonic)
                Spacer()
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(.orange.opacity(0.04))
            )
            ExecutionButton { count in
                let cycles = QWord(bitPattern: Int64(count))
                Task {
                    appFsm.push(parameter: cycles)
                    try? await appFsm.transition(event: .MEX)
                }
            }
            .font(.controlButton)
        }
        .padding(.top, layoutBucket < .semiRegular ? 2 : 8)
    }
}

#if canImport(Zydis)
extension ZydisDisassembledInstruction {
    var mnemonic: String {
        /// https://forums.swift.org/t/c-char-array-to-swift-string/59749/4
        withUnsafePointer(to: self.text) {
            guard
                let cString = $0.pointer(to: \.0)
            else { return "" }
            return String(cString: cString)
        }
    }
}
#endif // canImport(Zydi)

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    MnemonicPanel()
        .environment(device)
        .environment(panels)
        .onAppear {
            print(panels.instruction)
        }
}
