import SwiftUI

/// https://nilcoalescing.com/blog/CustomLazyListInSwiftUI
struct LazyList<Items: RandomAccessCollection, Content: View>: View where Items.Element: Hashable {
    let items: Items
    let rowHeight: CGFloat

    @ViewBuilder
    var content: (Int, Items.Element) -> Content

    @State var visibleRange: Range<Int> = 0..<1

    struct RowData: Identifiable {
        let visibleRangeId: Int
        let index: Int
        let value: Items.Element
        /// Identifiable
        var id: Int { visibleRangeId }
    }

    var visibleRows: [RowData] {
        if items.isEmpty { return [] }
        let lowerBound = min(
            max(0, visibleRange.lowerBound),
            items.count - 1
        )
        let upperBound = max(
            min(items.count, visibleRange.upperBound),
            lowerBound + 1
        )
        let visibleCount = upperBound - lowerBound
        let startIndex = items.index(
            items.startIndex,
            offsetBy: lowerBound
        )
        return (lowerBound..<upperBound).map { offset in
            let index = items.index(
                startIndex,
                offsetBy: offset - lowerBound
            )
            return RowData(
                visibleRangeId: offset % visibleCount,
                index: offset,
                value: items[index]
            )
        }
    }

    var body: some View {
        ScrollView(.vertical) {
            OffsetLayout(
                totalRowCount: items.count,
                rowHeight: rowHeight
            ) {
                ForEach(visibleRows) { row in
                    content(row.index, row.value)
                        .layoutValue(
                            key: LayoutIndex.self, value: row.index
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
            let index = subview[LayoutIndex.self]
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

#Preview("LazyList") {
    @Previewable
    @State var items: [UInt32] = (0..<1024 * 1024).enumerated().map { index, _ in .init(index) }

    LazyList(items: items, rowHeight: 42) { _, value in
        HStack {
            SampleRow(value: value)
        }
    }
}

struct SampleRow: View {
    let value: UInt32
    @State var text: String = ""

    var body: some View {
        TextField("\(String(format: "%08X", value))", text: $text)
            .font(Font.body.monospacedDigit())
            .onChange(of: value) { _, newID in
                self.text = ""  // see explaination in blog
            }
    }
}
