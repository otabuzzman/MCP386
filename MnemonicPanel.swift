import SwiftUI

import Free86
#if canImport(Zydis)
import Zydis
#endif

typealias Instruction = (mnemonic: String, length: Int)

struct MnemonicPanel: View {
    var instructionAddress: DWord
    var instruction: Binding<Instruction>  // updated by view (not read)

    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device

    private var disassemble: Instruction {
        #if canImport(Zydis)
        let mode = device.cpu.segs[.CS].shadow.isFlagRaised(.D) ?
            ZYDIS_MACHINE_MODE_LONG_COMPAT_32 :
            ZYDIS_MACHINE_MODE_REAL_16
        let address = ZyanU64(instructionAddress)
        var bytes = [ZyanU8](repeating: 0, count: 0x20).enumerated().map { offset, _ in
            device.mem[Int(instructionAddress + DWord(offset))]
        }
        var instruction = ZydisDisassembledInstruction()
        let zyan_status = ZydisDisassembleIntel(
            mode,
            address,
            &bytes,
            bytes.count,
            &instruction
        ) & 0x80000000 == 0
        return zyan_status ? (instruction.mnemonic, Int(instruction.info.length)) : ("inv", 1)
        #else
        return ("n/a", 1)
        #endif  // canImport(Zydis)
    }

    var body: some View {
        HStack {
            Text(instruction.wrappedValue.mnemonic)
                .font(
                    .system(size: Constant.mnemonicFontSize)
                    .monospaced()
                )
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(.orange)
                )
                .onAppear {
                    instruction.wrappedValue = disassemble
                }
            Button {
                try? appFsm.transition(event: .MIP)
            } label: {
                Image(systemName: "house")
            }
            Button {
                try? appFsm.transition(event: .MNN)
            } label: {
                HStack(spacing: 0) {
                    Image(systemName: "memorychip")
                        .rotationEffect(Angle(degrees: 90))
                    Image(systemName: "chevron.compact.forward")
                }
            }
            Button {
                try? appFsm.transition(event: .MEX)
            } label: {
                HStack(spacing: 0) {
                    Image(systemName: "cpu")
                    Image(systemName: "chevron.compact.forward")
                }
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
    @Previewable @State var instruction: Instruction = ("", 0)
    MnemonicPanel(instructionAddress: 0x000ffff0, instruction: $instruction)
        .environment(device)
        .environment(panels)
        .onAppear {
            print(instruction)
        }
}
