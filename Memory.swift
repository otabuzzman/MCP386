import SwiftUI

import Free86

struct Memory: View {
    @Environment(Device.self) var device

    @State var selected: DWord?
    
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            ForEach(0..<4, id: \.self) { digit in
                ZStack {
                    DSEG7Display<UInt8>(value: 8, size: Constant.elementFontSize)
                        .opacity(0)
                    Text("+\(digit)")
                }
            }
        }
        LazyList(
            items: device.mem,
            itemsPerRow: 4,
            startWithItem: 0,
            reverseOrder: true,
            rowHeight: 32
        ) { index, items in
            HStack {
                Text(String(format: "#%08X", index))
                    .font(
                        .system(size: Constant.addressFontSize)
                        .monospaced()
                    )
                Spacer()
                HStack(spacing: 0) {
                    ForEach(items, id: \.self) { byte in
                        DSEG7Display<Byte>(value: byte, size: Constant.elementFontSize)
                    }
                }
            }
            .padding(.vertical, -4)  // ?
            .selectable(value: DWord(index), selected: $selected)
        }
    }
}

#Preview {
    @Previewable
    @State var device = Device()
    Memory()
        .environment(device)
}
