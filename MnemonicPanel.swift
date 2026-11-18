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

    var body: some View {
        HStack {
            Button {
                try? appFsm.transition(event: .MNN)
            } label: {
                Image(systemName: "book")  // "sdram"
                    .foregroundStyle(.orange)
                    .font(Constant.controlButtonSize)
            }
            Text(panels.instruction.mnemonic)
                .font(
                    .system(size: Constant.mnemonicFontSize)
                    .monospaced()
                )
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(.orange)
                )
            Spacer()
            Button {
                try? appFsm.transition(event: .MEX)
            } label: {
                Image(systemName: "playpause")
                    .foregroundStyle(.orange)
                    .font(Constant.controlButtonSize)
            }
        }
        .onKeyPress(.return) {
            try? appFsm.transition(event: .SBM)
            return .handled
        }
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
