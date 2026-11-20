import SwiftUI

import Free86

struct MemoryPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    private func isByteOfInstruction(at address: Int) -> Color {
        let instructionAddressOffset = address - Int(panels.instruction.address)
        guard instructionAddressOffset >= 0 else { return .clear }
        return instructionAddressOffset < panels.instruction.length ? .orange.opacity(0.08) : .clear
    }

    var body: some View {
        @Bindable var panels = panels
        HStack(spacing: 0) {
            BinFilePicker { url in
                try? device.mem.load(url, at: panels.upper)
            }
            Button {
                try? appFsm.transition(event: .RST)
            } label: {
                Image(systemName: "arrow.trianglehead.counterclockwise")
                    .foregroundStyle(Color.accentColor)
                    .opacity(panels.reset ? 0.5 : 1.0)
                    .font(Constant.controlButtonSize)
            }
            .disabled(panels.reset)
            Button {
                try? appFsm.transition(event: .NMI)
            } label: {
                Image(systemName: "bolt.trianglebadge.exclamationmark.fill")
                    .foregroundStyle(Color.accentColor)
                    .font(Constant.controlButtonSize)
            }
            Button {
                try? appFsm.transition(event: .INT)
            } label: {
                Image(systemName: "flag.fill")
                    .foregroundStyle(Color.accentColor)
                    .font(Constant.controlButtonSize)
            }
            Image(systemName: "bell.fill")
                .foregroundStyle((panels.error ? .red : panels.event ? .yellow : Color(.systemGray4)).opacity(0.36))
                .font(Constant.controlButtonSize)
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
            startWithItem: panels.scrollToMemoryAddress,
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
                                    .foregroundStyle(.primary)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(isByteOfInstruction(at: address + byte))
                        )
                    }
                }
            }
            .padding(.vertical, -4)  // ?
            .selectable(value: DWord(address), selected: $panels.selectedMemoryAddress) { lhs, rhs in
                guard let rhs = rhs else { return false }
                return lhs == rhs & ~3
            } action: { _ in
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
    MemoryPanel()
        .environment(device)
        .environment(panels)
}
