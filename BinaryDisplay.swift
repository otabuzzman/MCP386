import SwiftUI

struct BinaryDisplay<T: FixedWidthInteger>: View {
    @Binding var value: T
    var label: [Int: String]?

    @Environment(\.globalLayoutBucket) private var layoutBucket

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach((0..<T.bitWidth).reversed(), id: \.self) { bit in
                VStack {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(value & (1 << bit) != 0 ? .primary : Color(.systemGray6))
                        .contentShape(Rectangle())
                        .onTapGesture {
                            value ^= 1 << bit
                        }
                    let compactDefaultLabel = bit == 0 ? "0" : bit % 8 == 0 ? "." : " "
                    let compactLabel = label?.count ?? 0 > 0 ? label?[bit] ?? " " : compactDefaultLabel
                    let regularDefaultLabel = bit % 8 == 0 ? "\(bit)" : " "
                    let regularLabel = label?.count ?? 0 > 0 ? label?[bit] ?? " " : regularDefaultLabel
                    Text(label == nil ? " " : layoutBucket == .compact ? compactLabel : regularLabel)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 2)
    }

    private var overlappingBitLabel: [Int: Bool] {
        var overlapping: [Int: Bool] = [:]
        var previousKey: Int?
        for k in (label?.keys.sorted() ?? []) {
            let isPreviousOverlapping = previousKey.map {
                k == $0 + 1 && overlapping[$0] == false
            } ?? false
            overlapping[k] = isPreviousOverlapping ? true : false
            previousKey = k
        }
        return overlapping
    }
}

#Preview {
    @Previewable @State var value: UInt16 = 0x55aa
    BinaryDisplay(value: $value, label: [15: "15"])
}

