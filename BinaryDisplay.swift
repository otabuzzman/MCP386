import SwiftUI

struct BinaryDisplay<T>: View where T: FixedWidthInteger {
    @Binding var value: T
    var label: [Int:String]?

    var body: some View {
        HStack(spacing: 4) {
            ForEach((0..<T.bitWidth).reversed(), id: \.self) { bit in
                VStack {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(value & (1 << bit) != 0 ? Color.primary : Color(.systemGray6))
                        .contentShape(Rectangle())
                        .onTapGesture {
                            value ^= 1 << bit
                        }
                    Spacer()
                    Text(label == nil ? " " : label?[bit] ?? (bit % 4 == 0 ? "\(bit)" : " "))
                        .monospaced()
                }
            }
        }
    }
}

#Preview {
    @Previewable
    @State var value: UInt16 = 0x55aa

    BinaryDisplay<UInt16>(value: $value, label: [15: "15"])
}
