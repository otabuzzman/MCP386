import SwiftUI

struct BinaryDisplay<T>: View where T: FixedWidthInteger {
    @Binding var value: T

    var body: some View {
        HStack(spacing: 4) {
            ForEach((0..<MemoryLayout<T>.size * 2 * 4).reversed(), id: \.self) { bit in
                RoundedRectangle(cornerRadius: 1)
                    .fill(value & (1 << bit) != 0 ? Color.primary : Color(.systemGray6))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        value ^= 1 << bit
                    }
            }
        }
    }
}

#Preview {
    @Previewable
    @State var value: UInt16 = 0x55aa

    BinaryDisplay<UInt16>(value: $value)
}
