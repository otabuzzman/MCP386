import SwiftUI

#if canImport(Zydis)
import Free86
import Zydis

struct MnemonicPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    private var disassemble: String {
        var bytes = [ZyanU8](repeating: 0, count: 0x20).enumerated().map { offset, _ in
            device.mem[panels.upper + DWord(offset)]
        }
        var instruction = ZydisDisassembledInstruction()
        let zyan_status = ZydisDisassembleIntel(
            ZYDIS_MACHINE_MODE_LONG_64,
            ZyanU64(panels.upper),
            &bytes, bytes.count,
            &instruction
        )
        return zyan_status & 0x80000000 == 0 ? instruction.mnemonic : "inv"
    }

    var body: some View {
    }
}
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

#Preview {
    MnemonicPanel()
}
#else  // Swift Playground
struct MnemonicPanel: View {
    var body: some View {
        EmptyView()
    }
}
#endif  // canImport(Zydis)
