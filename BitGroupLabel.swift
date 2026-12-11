import SwiftUI

struct BitGroupLabel: View {
    let label: [(Int, String)]
    var lineWidth: CGFloat = 2
    var lineColor = Color(.systemGray6)

    private var innerDelimiter: some View {
        Rectangle().fill(lineColor).frame(width: lineWidth)
    }
    private var outerDelimiter: some View {
        HStack(spacing: 0) {
            innerDelimiter
            Spacer()
            innerDelimiter
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let bitWidth = proxy.size.width / 32

            switch label.count {
            case 0:
                EmptyView()
            default:
                outerDelimiter
                HStack(alignment: .top, spacing: 0) {
                    ForEach(0..<label.count, id: \.self) { l in
                        let offset = l == 0 ? lineWidth / 2 : lineWidth
                        Text(label[l].1)
                            .lineLimit(1)
                            .frame(width: CGFloat(label[l].0) * bitWidth - offset)
                        if label.count - 1 > l {
                            innerDelimiter
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    VStack {
        Group {
            BitGroupLabel(label: [], lineColor: .primary)
                .background(.orange.opacity(0.1))
            BitGroupLabel(label: [(32, "DWord")], lineColor: .primary)
                .background(.orange.opacity(0.1))
            BitGroupLabel(label: [(16, "Word"), (16, "Word")], lineColor: .primary)
                .background(.orange.opacity(0.1))
            BitGroupLabel(label: [(8, "Byte"), (16, "Word"), (8, "Byte")], lineColor: .primary)
                .background(.orange.opacity(0.1))
            BitGroupLabel(label: [(8, "Byte"), (16, " "), (8, "Byte")], lineColor: .primary)
                .background(.orange.opacity(0.1))
        }
        .frame(height: 24)
    }
    .padding()
}
