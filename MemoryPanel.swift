import SwiftUI

import Free86

struct MemoryPanel: View {
    var scrollToAddress = 0

    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    private func isByteOfInstruction(at address: Int) -> Bool {
        let instructionAddressOffset = address - Int(panels.instructionAddress)
        guard instructionAddressOffset >= 0 else { return false }
        return instructionAddressOffset < panels.instruction.length
    }

    var body: some View {
        @Bindable var panels = panels
        HStack(spacing: 0) {
            Spacer()
            ForEach(0..<4, id: \.self) { digit in
                ZStack {
                    DSEG7Display<Byte>(value: 8, size: Constant.elementFontSize)
                        .opacity(0)
                    Text("+\(digit)")
                }
            }
        }
        LazyList(
            items: device.mem,
            itemsPerRow: 4,  // DWord
            visibleRows: $panels.visibleMemoryDWords,
            startWithItem: scrollToAddress,
            rowHeight: 32
        ) { address, dword in
            HStack {
                Text(String(format: "#%08X", address))
                    .font(
                        .system(size: Constant.addressFontSize)
                        .monospaced()
                    )
                Spacer()
                HStack(spacing: 0) {
                    ForEach(0..<4) { byte in
                        Group {
                            if let selectedAddress = panels.selectedMemoryAddress {
                                DSEG7Display<Byte>(value: dword[byte], size: Constant.elementFontSize)
                                    .foregroundStyle(selectedAddress == address + byte ? Color.accentColor : Color.primary)
                            } else {
                                DSEG7Display<Byte>(value: dword[byte], size: Constant.elementFontSize)
                                    .foregroundStyle(Color.primary)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(isByteOfInstruction(at: address + byte) ? Color.orange : Color.clear, lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.vertical, -4)  // ?
            .selectable(value: DWord(address), selected: $panels.selectedMemoryAddress) { lhs, rhs in
                guard let rhs = rhs else { return false }
                return lhs == rhs & ~3
            } action: {
                appFsm.push(parameter: device)
                appFsm.push(parameter: panels)
                try? appFsm.transition(event: .LDM)
            }
        }
        .onScrollPhaseChange {
            guard $0 == .interacting, $1 == .idle else { return }  // manual scrolling
            panels.scrollToMemoryAddress = panels.visibleMemoryDWords.lowerBound * 4
        }
    }
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    MemoryPanel(scrollToAddress: 0x4711)
        .environment(device)
        .environment(panels)
}
