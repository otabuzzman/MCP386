import SwiftUI

/// https://nilcoalescing.com/blog/CustomLazyListInSwiftUI
struct LazyList<Items: RandomAccessCollection, Content: View>: View where Items.Element: Hashable {
    let items: Items
    var itemsPerRow = 1
    var startWithItem = 0
    var reverseOrder = false
    let rowHeight: CGFloat

    @ViewBuilder
    var content: (Int, [Items.Element]) -> Content

    @State  // make property immutable within body
    var visibleRowsRange: Range<Int> = 0..<1

    struct RowData: Identifiable {
        let visibleRowId: Int
        let itemIndex: Int  // list items index of 1st item in row
        let index: Int
        let items: [Items.Element]
        /// Identifiable
        var id: Int { visibleRowId }
    }

    var totalRowCount: Int {
        (items.count + itemsPerRow - 1) / itemsPerRow
    }

    var computeVisibleRowsData: [RowData] {
        if items.isEmpty { return [] }
        let lowerBound = min(
            max(0, visibleRowsRange.lowerBound),
            max(0, totalRowCount - 1)
        )
        let upperBound = max(
            min(totalRowCount, visibleRowsRange.upperBound),
            lowerBound + 1
        )
        let visibleCount = upperBound - lowerBound

        return (lowerBound..<upperBound).map { offset in
            let startItemIndex: Int
            let endItemIndex: Int
            if reverseOrder {
                endItemIndex = max(0, items.count - offset * itemsPerRow)
                startItemIndex = max(0, endItemIndex - itemsPerRow)
            } else {
                startItemIndex = offset * itemsPerRow
                endItemIndex = min(items.count, startItemIndex + itemsPerRow)
            }
            let values = (startItemIndex..<endItemIndex).map { index in
                items[items.index(items.startIndex, offsetBy: index)]
            }
            return RowData(
                visibleRowId: offset % max(1, visibleCount),
                itemIndex: startItemIndex,
                index: offset * itemsPerRow,
                items: values
            )
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical) {
                OffsetLayout(
                    totalRowCount: totalRowCount,
                    itemsPerRow: itemsPerRow,
                    rowHeight: rowHeight
                ) {
                    let rowIndex = computeRowIndex(for: startWithItem)
                    Color.clear
                        .frame(height: rowHeight)
                        .layoutValue(
                            key: LayoutIndex.self,
                            value: rowIndex * itemsPerRow
                        )
                        .id(rowIndex)
                    ForEach(computeVisibleRowsData) { row in
                        content(row.itemIndex, row.items)
                            .layoutValue(
                                key: LayoutIndex.self,
                                value: row.index
                            )
                    }
                }
            }
            .onAppear {
                scrollToStartItemIndex()
                let rowIndex = computeRowIndex(for: startWithItem)
                DispatchQueue.main.async {
                    proxy.scrollTo(rowIndex, anchor: reverseOrder ? .bottom : .top)
                }
            }
            .onChange(of: startWithItem) {
                scrollToStartItemIndex()
                let rowIndex = computeRowIndex(for: startWithItem)
                DispatchQueue.main.async {
                    proxy.scrollTo(rowIndex, anchor: reverseOrder ? .bottom : .top)
                }
            }
            .onScrollGeometryChange(
                for: Range<Int>.self,
                of: { geometry in
                    computeVisibleRowsRange(in: geometry.visibleRect)
                },
                action: { _, newValue in
                    visibleRowsRange = newValue
                }
            )
        }
    }

    func computeVisibleRowsRange(in rect: CGRect) -> Range<Int> {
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

    func computeRowIndex(for itemIndex: Int) -> Int {
        if items.isEmpty { return 0 }
        let clamped = min(max(0, itemIndex), max(0, items.count - 1))
        if reverseOrder {
            return max(0, (items.count - itemsPerRow - clamped - 1) / itemsPerRow)
        } else {
            return clamped / itemsPerRow
        }
    }

    func scrollToStartItemIndex() {
        guard
            totalRowCount > 0
        else {
            visibleRowsRange = 0..<1 ; return
        }
        let rowIndex = computeRowIndex(for: startWithItem)
        let lowerBound = min(max(0, rowIndex), max(0, totalRowCount - visibleRowsRange.count))
        let upperBound = min(totalRowCount, lowerBound + visibleRowsRange.count)
        visibleRowsRange = lowerBound..<upperBound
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

    LazyList(
        items: items,
        itemsPerRow: 4,
        startWithItem: 128,
        reverseOrder: true,
        rowHeight: 42
    ) { index, items in
        HStack {
            Text("\(index)")
            HStack(spacing: 0) {
                SampleRow(values: items)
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
