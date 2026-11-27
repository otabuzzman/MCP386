import SwiftUI

struct BitGroupLabel: View {
    let label: [String]
    var lineWidth: CGFloat = 2
    var lineColor = Color(.systemGray6)

    private var innerDelimiter: some View {
        Rectangle().fill(lineColor).frame(width: lineWidth)
    }
    private var outerDelimiter: some View {
        HStack(spacing: 0) {
            innerDelimiter
                .offset(x: -lineWidth)
            Spacer()
            innerDelimiter
                .offset(x: lineWidth)
        }
    }

    var body: some View {
        GeometryReader { geometry in
            let frameWidth = geometry.size.width
           
            ZStack {
                switch label.count {
                case 1:
                    let groupWidth = frameWidth

                    outerDelimiter
                    Text(label[0])
                        .frame(width: groupWidth)
                case 2:
                    let groupWidth = (frameWidth - lineWidth) / 2

                    outerDelimiter
                    HStack(spacing: 0) {
                        Text(label[0])
                            .frame(width: groupWidth)
                        innerDelimiter
                        Text(label[1])
                            .frame(width: groupWidth)
                    }
                case 3:
                    let groupWidth = (frameWidth - 2 * lineWidth) / 4
                   
                    outerDelimiter
                    HStack(spacing: 0) {
                        Text(label[0])
                            .frame(width: groupWidth)
                        innerDelimiter
                        Text(label[1])
                            .frame(width: 2 * groupWidth)
                        innerDelimiter
                        Text(label[2])
                            .frame(width: groupWidth)
                    }
                default:
                    EmptyView()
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
            BitGroupLabel(label: ["DWord"], lineColor: .primary)
                .background(.orange.opacity(0.1))
            BitGroupLabel(label: ["Word", "Word"], lineColor: .primary)
                .background(.orange.opacity(0.1))
            BitGroupLabel(label: ["Byte", "Word", "Byte"], lineColor: .primary)
                .background(.orange.opacity(0.1))
            BitGroupLabel(label: ["Byte", "", "Byte"], lineColor: .primary)
                .background(.orange.opacity(0.1))
        }
        .frame(height: 24)
    }
    .padding()
}
