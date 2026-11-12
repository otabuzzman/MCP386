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
            BinFilePicker { url in
                try? device.mem.load(url, at: panels.upper)
            }
            Button {
                try? appFsm.transition(event: .MNN)
            } label: {
                Image(systemName: "text.redaction")  // "sdram"
                    .resizable()
                    .foregroundStyle(.orange)
                    .frame(width: Constant.mnemonicButtonSize, height: Constant.mnemonicButtonSize)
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
                Image(systemName: "cpu")
                    .resizable()
                    .foregroundStyle(.orange)
                    .frame(width: Constant.mnemonicExecuteButtonSize, height: Constant.mnemonicExecuteButtonSize)
            }
        }
    }
}

func disassemble(address: DWord, _ panels: Panels, _ device: Device) -> Instruction {
    #if canImport(Zydis)
    let mode = device.cpu.is32Bit ?
        ZYDIS_MACHINE_MODE_LONG_COMPAT_32 :
        ZYDIS_MACHINE_MODE_REAL_16
    var bytes = [ZyanU8](repeating: 0, count: 0x20).enumerated().map { offset, _ in
        device.mem[Int(address + DWord(offset))]
    }
    var instruction = ZydisDisassembledInstruction()
    let zyan_status = ZydisDisassembleIntel(
        mode,
        ZyanU64(address),
        &bytes,
        bytes.count,
        &instruction
    ) & 0x80000000 == 0
    return zyan_status ? (address, instruction.mnemonic, Int(instruction.info.length)) : (0, "inv", 1)
    #else
    return (address, "n/a", 1)
    #endif  // canImport(Zydis)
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

func execute(_ panels: Panels, _ device: Device) async throws {
    do {
        try await device.cpu.fetchDecodeExecute(cycles: 1)
        if device.cpu.halted {
            return
        }
    } catch let exception as Interrupt {
        panels.exception = exception
    } catch let event as Free86.Event {
        return
    } catch {
        throw error
    }
}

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
