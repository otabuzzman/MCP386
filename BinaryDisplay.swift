import SwiftUI

struct BinaryDisplay<T>: View where T: FixedWidthInteger {
    @Binding var value: T
    var label: [Int:String]?

    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    var body: some View {
        HStack(spacing: 4) {
            ForEach((0..<T.bitWidth).reversed(), id: \.self) { bit in
                VStack {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(value & (1 << bit) != 0 ? Color.primary : Color(.systemGray6))
                        .fixedSize(horizontal: false, vertical: true)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            value ^= 1 << bit
                        }
                    if horizontalSizeClass == .compact {
                        Text(label == nil ? " " : bit == 0 ? "0" : bit % 8 == 0 ? "." : " ")
                            .monospaced()
                    } else {
                        Text(label == nil ? " " : label?[bit] ?? (bit % 8 == 0 ? "\(bit)" : " "))
                            .monospaced()
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable
    @State var value: UInt16 = 0x55aa

    BinaryDisplay(value: $value, label: [15: "15"])
}
