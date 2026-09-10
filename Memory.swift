import SwiftUI

import Free86

struct Memory: View {
    var memory: MemoryIO<DWord>
    var address = 0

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
            items: memory,
            itemsPerRow: 4,
            startWithItem: address,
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
                        DSEG7Display<UInt8>(value: byte, size: Constant.elementFontSize)
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable
    @State var memory: MemoryIO<DWord> = .init(capacity: DWord(16 * 1024 * 1024))
    Memory(memory: memory)
}
