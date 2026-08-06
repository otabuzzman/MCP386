import SwiftUI

struct BinaryDigit: View {
    @Binding var value: Int
    var width: Double

    @State private var bits: [Bool] = [false, false, false, false]
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(0..<4, id: \.self) { index in
                RoundedRectangle(cornerRadius: 4)
                    .fill((value & (1 << (3 - index))) != 0 ? Color.primary : Color(.systemGray6))
                    .frame(height: min(width * 0.24, 24))
                    /// smooth animation on state change
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: bits[index])
                .contentShape(Rectangle())  // make whole view tap sensitive
                .onTapGesture {
                    bits[index].toggle()
                    if bits[index] {
                        value |= 1 << (3 - index)
                    } else {
                        value &= ~(1 << (3 - index))
                    }
                }
            }
        }
        .frame(width: width)
    }
}

#Preview("BinaryDigit") {
    @Previewable
    @State var value: Int = 2
    
    BinaryDigit(value: $value, width: 96)
}
