import SwiftUI

import Free86

#if canImport(Zydis)
import Zydis

struct MnemonicPanel: View {
    var disassemblyStartAddress: DWord

    @Environment(Device.self) var device

    private var disassemble: String {
        let mode = device.cpu.segs[.CS].shadow.isFlagRaised(.D) ?
            ZYDIS_MACHINE_MODE_LONG_COMPAT_32 :
            ZYDIS_MACHINE_MODE_REAL_16
        let address = ZyanU64(disassemblyStartAddress)
        var bytes = [ZyanU8](repeating: 0, count: 0x20).enumerated().map { offset, _ in
            device.mem[disassemblyStartAddress + DWord(offset)]
        }
        var instruction = ZydisDisassembledInstruction()
        let zyan_status = ZydisDisassembleIntel(mode, address, &bytes, bytes.count, &instruction)
        return zyan_status & 0x80000000 == 0 ? instruction.mnemonic : "inv"
    }

    var body: some View {
        Text(disassemble)
            .font(
                .system(size: Constant.addressFontSize)
                .monospaced()
            )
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
    MnemonicPanel(disassemblyStartAddress: 0x000ffff0)
}
#else  // Swift Playground
struct MnemonicPanel: View {
    var disassemblyStartAddress: DWord

    var body: some View {
        EmptyView()
    }
}
#endif  // canImport(Zydis)
