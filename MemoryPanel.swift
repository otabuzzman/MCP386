import SwiftUI

import Free86

struct MemoryPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @Environment(\.globalLayoutBucket) var layoutBucket
    @Environment(\.typography) var typography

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
            .foregroundStyle(panels.isExecuting ? Color(.systemGray2) : Color.accentColor)
            .disabled(panels.isExecuting)
            Button {
                Task { try? await appFsm.transition(event: .RST) }
            } label: {
                Image(systemName: "arrow.trianglehead.counterclockwise")
                    .font(.controlButton)
            }
            .foregroundStyle(panels.reset ? Color(.systemGray2) : Color.accentColor)
            .disabled(panels.reset)
            Button {
                Task { try? await appFsm.transition(event: .NMI) }
            } label: {
                Image(systemName: "bolt.trianglebadge.exclamationmark.fill")
                    .font(.controlButton)
            }
            .foregroundStyle(panels.error || panels.reset ? Color(.systemGray2) : Color.accentColor)
            .disabled(panels.error || panels.reset)
            Button {
                Task { try? await appFsm.transition(event: .INT) }
            } label: {
                Image(systemName: "bolt.fill")
                    .font(.controlButton)
            }
            .foregroundStyle(panels.error || panels.reset ? Color(.systemGray2) : Color.accentColor)
            .disabled(panels.error || panels.reset)
            Image(systemName: "bell.fill")
                .foregroundStyle((panels.error ? .red : panels.event ? .yellow : Color(.systemGray4)).opacity(0.36))
                .font(.controlButton)
            Spacer()
            ForEach(0..<4, id: \.self) { digit in
                ZStack {
                    DSEG7Display<Byte>(value: 8)
                        .font(.memoryBytes)
                        .opacity(0)
                    Text("+\(digit)")
                        .font(.registerName)
                }
            }
        }
        LazyList(
            items: device.mem,
            itemsPerRow: 4,  // DWord
            visibleRows: $panels.visibleMemoryDWords,
            startWithItem: panels.scrollToMemoryAddress,
            rowHeight: typography.memoryBytes + 8
        ) { address, dword in
            HStack {
                Text(String(format: "#%08X", address))
                    .font(.memoryAddress)
                Spacer()
                HStack(spacing: 0) {
                    ForEach(0..<4) { byte in
                        let char = Character(Unicode.Scalar(dword[byte]))
                        Text((char.asciiValue ?? 0 > 31) ? String(char) : ".")
                    }
                    .font(.memoryAddress)
                }
                .padding(.horizontal, 8)
                .padding(.trailing, layoutBucket == .compact ? 8 : 18)
                HStack(spacing: 0) {
                    ForEach(0..<4) { byte in
                        Group {
                            if let selectedAddress = panels.selectedMemoryAddress {
                                DSEG7Display<Byte>(value: dword[byte])
                                    .font(.memoryBytes)
                                    .foregroundStyle(selectedAddress == address + byte ? Color.accentColor : Color.primary)
                            } else {
                                DSEG7Display<Byte>(value: dword[byte])
                                    .font(.memoryBytes)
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
                Task { try? await appFsm.transition(event: .LDM) }
            }
        }
        .onScrollPhaseChange {
            guard $0 == .interacting, $1 == .idle else { return }  // manual scrolling
            panels.scrollToMemoryAddress = panels.visibleMemoryDWords.lowerBound * 4
        }
        .disabled(panels.isExecuting)
    }
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    MemoryPanel()
        .environment(device)
        .environment(panels)
}
