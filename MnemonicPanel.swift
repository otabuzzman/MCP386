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
                    .foregroundStyle(Color.accentColor)
                    .font(Constant.controlButtonSize)
            }
            HStack {
                Text(panels.instruction.mnemonic)
                    .font(
                        .system(size: Constant.mnemonicFontSize)
                        .monospaced()
                    )
                Spacer()
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(.orange.opacity(0.04))
            )
            Button {
                try? appFsm.transition(event: .MEX)
            } label: {
                Image(systemName: "playpause")
                    .foregroundStyle(Color.accentColor)
                    .font(Constant.controlButtonSize)
            }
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
