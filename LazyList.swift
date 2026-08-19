import SwiftUI

/// https://nilcoalescing.com/blog/CustomLazyListInSwiftUI
struct LazyList<Items: RandomAccessCollection, Content: View>: View where Items.Element: Hashable {
    let items: Items
    var itemsPerChunk = 1
    var reverseOrder = false
    let rowHeight: CGFloat

    @ViewBuilder
    var content: (Int, [Items.Element]) -> Content

    @State var visibleRange: Range<Int> = 0..<1

    struct RowData: Identifiable {
        let visibleRangeId: Int
        let itemIndex: Int
        let chunkIndex: Int
        let chunkValues: [Items.Element]
        /// Identifiable
        var id: Int { visibleRangeId }
    }

    var totalRowCount: Int {
        (items.count + itemsPerChunk - 1) / itemsPerChunk
    }

    var visibleRows: [RowData] {
        if items.isEmpty { return [] }
        let lowerBound = min(
            max(0, visibleRange.lowerBound),
            totalRowCount - 1
        )
        let upperBound = max(
            min(totalRowCount, visibleRange.upperBound),
            lowerBound + 1
        )
        let visibleCount = upperBound - lowerBound

        return (lowerBound..<upperBound).map { offset in
            let startItemIndex: Int
            let endItemIndex: Int
            if reverseOrder {
                endItemIndex = max(0, items.count - offset * itemsPerChunk)
                startItemIndex = max(0, endItemIndex - itemsPerChunk)

            } else {
                startItemIndex = offset * itemsPerChunk
                endItemIndex = min(items.count, startItemIndex + itemsPerChunk)
            }
            let values = (startItemIndex..<endItemIndex).map { index in
                items[items.index(items.startIndex, offsetBy: index)]
            }
            return RowData(
                visibleRangeId: offset % visibleCount,
                itemIndex: startItemIndex,
                chunkIndex: offset * itemsPerChunk,
                chunkValues: values
            )
        }
    }

    var body: some View {
        ScrollView(.vertical) {
            OffsetLayout(
                totalRowCount: totalRowCount,
                itemsPerRow: itemsPerChunk,
                rowHeight: rowHeight,
            ) {
                ForEach(visibleRows) { row in
                    content(row.itemIndex, row.chunkValues)
                        .layoutValue(
                            key: LayoutIndex.self,
                            value: row.chunkIndex
                        )
                }
            }
        }
        .onScrollGeometryChange(
            for: Range<Int>.self,
            of: { geometry in
                self.computeVisibleRange(in: geometry.visibleRect)
            },
            action: { oldValue, newValue in
                self.visibleRange = newValue
            }
        )
    }

    func computeVisibleRange(in rect: CGRect) -> Range<Int> {
        let lowerBound = Int(
            max(0, floor(rect.minY / rowHeight))
        )
        let rowsThatFitInRange = Int(
            ceil(rect.height / rowHeight)
        )
        let upperBound = max(
            lowerBound + rowsThatFitInRange,
            lowerBound + 1
        )

        return lowerBound..<upperBound
    }
}

struct OffsetLayout: Layout {
    let totalRowCount: Int
    let itemsPerRow: Int
    let rowHeight: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        CGSize(
            width: proposal.width ?? 0,
            height: rowHeight * CGFloat(totalRowCount)
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        for subview in subviews {
            let index = subview[LayoutIndex.self] / itemsPerRow

            subview.place(
                at: CGPoint(
                    x: bounds.midX,
                    y: bounds.minY + rowHeight * CGFloat(index)
                ),
                anchor: .top,
                proposal: .init(
                    width: proposal.width,
                    height: rowHeight
                )
            )
        }
    }
}

struct LayoutIndex: LayoutValueKey {
    static let defaultValue: Int = 0
}

#Preview {
    @Previewable
    @State var items: [UInt8] = (0..<1024 * 1024).enumerated().map { index, _ in .init(0x42) }

    LazyList(items: items, itemsPerChunk: 4, reverseOrder: true, rowHeight: 42) { index, chunk in
        HStack {
            Text("\(index)")
            HStack(spacing: 0) {
                SampleRow(values: chunk)
            }
        }
    }
}

struct SampleRow: View {
    let values: [UInt8]
    @State var text: String = ""

    var body: some View {
        ForEach(values, id: \.self) { value in
            Text("\(String(format: "%02X", value))")
                .font(Font.body.monospacedDigit())
        }
    }
}
