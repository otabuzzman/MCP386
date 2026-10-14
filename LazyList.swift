import SwiftUI
import UIKit

/// https://nilcoalescing.com/blog/CustomLazyListInSwiftUI
struct LazyList<Items: RandomAccessCollection, Content: View>: View {
    let items: Items
    var itemsPerRow = 1
    var visibleRows: Binding<Range<Int>>  // updated by view (not read)
    var startWithItem = 0
    var reverseOrder = false
    let rowHeight: CGFloat

    @ViewBuilder
    var content: (Int, [Items.Element]) -> Content

    var totalRowCount: Int {
        guard items.count > 0, itemsPerRow > 0 else { return 0 }
        return (items.count + itemsPerRow - 1) / itemsPerRow
    }

    struct RowRecord: Identifiable {
        let rowId: Int
        let index: Int
        let items: [Items.Element]
        let firstItemIndex: Int  // list index of 1st item in row
        /// Identifiable
        var id: Int { rowId }
    }

    var visibleRowRecords: [RowRecord] {
        guard totalRowCount > 0 else { return [] }
        let lowerBound = min(
            max(0, visibleRows.wrappedValue.lowerBound),
            totalRowCount - 1
        )
        let upperBound = max(
            min(totalRowCount, visibleRows.wrappedValue.upperBound),
            lowerBound + 1
        )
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
            return RowRecord(
                rowId: offset % upperBound - lowerBound,
                index: offset * itemsPerRow,
                items: values,
                firstItemIndex: startItemIndex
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
                    // ScrollToTopDisabler()  // disables iOS standard behaviour
                    let rowIndex = computeRowIndex(for: startWithItem)
                    Color.clear  // invisible anchor for proxy.scrollTo
                        .frame(height: rowHeight)
                        .layoutValue(
                            key: LayoutIndex.self,
                            value: rowIndex * itemsPerRow
                        )
                        .id(rowIndex)
                    ForEach(visibleRowRecords) { rowRecord in
                        content(rowRecord.firstItemIndex, rowRecord.items)
                            .layoutValue(
                                key: LayoutIndex.self,
                                value: rowRecord.index
                            )
                    }
                }
            }
            .onAppear {
                scrollToStartItemIndex()
                let rowIndex = computeRowIndex(for: startWithItem)
                proxy.scrollTo(rowIndex, anchor: reverseOrder ? .bottom : .top)
            }
            .onChange(of: startWithItem) {
                scrollToStartItemIndex()
                let rowIndex = computeRowIndex(for: startWithItem)
                withAnimation(.easeOut(duration: 0.5)) {
                    proxy.scrollTo(rowIndex, anchor: reverseOrder ? .bottom : .top)
                }
            }
            .onScrollGeometryChange(
                for: Range<Int>.self,
                of: { geometry in
                    computeVisibleRowsRange(in: geometry.visibleRect)
                },
                action: { _, newValue in
                    visibleRows.wrappedValue = newValue
                }
            )
        }
    }

    func computeVisibleRowsRange(in rect: CGRect) -> Range<Int> {
        guard rowHeight > 0 else { return 0..<1 }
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
        guard totalRowCount > 0 else { return 0 }
        if items.isEmpty { return 0 }
        let clamped = min(itemIndex, items.count - 1)
        if reverseOrder {
            return (items.count - itemsPerRow - clamped) / itemsPerRow
        } else {
            return clamped / itemsPerRow
        }
    }

    func scrollToStartItemIndex() {
        guard totalRowCount > 0 else { return }
        let rowIndex = computeRowIndex(for: startWithItem)
        let lowerBound = min(rowIndex, totalRowCount - visibleRows.wrappedValue.count)
        let upperBound = min(totalRowCount, lowerBound + visibleRows.wrappedValue.count)
        visibleRows.wrappedValue = lowerBound..<upperBound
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

struct ScrollToTopDisabler: UIViewRepresentable {
    private class ScrollToTopDisabled: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            var uiView: UIView? = self
            while let parent = uiView?.superview {
                if let uiScrollView = parent as? UIScrollView {
                    uiScrollView.scrollsToTop = false
                    break
                }
                uiView = parent
            }
        }
    }

    func makeUIView(context: Context) -> UIView {
        ScrollToTopDisabled()
    }

    func updateUIView(_ uiView: UIView, context: Context) { }
}

#Preview {
    @Previewable @State var items: [UInt8] = (0..<1024 * 1024).enumerated().map { index, _ in .init(0x42) }
    @Previewable @State var visibleRows = 0..<1
    LazyList(
        items: items,
        itemsPerRow: 4,
        visibleRows: $visibleRows,
        startWithItem: 128,
        reverseOrder: true,
        rowHeight: 42
    ) { index, items in
        HStack {
            Text("\(index)")
            HStack(spacing: 0) {
                ForEach(items, id: \.self) { item in
                    Text("\(String(format: "%02X", item))")
                        .font(Font.body.monospacedDigit())
                }
            }
        }
    }
    .onAppear {
        print(visibleRows.count)
    }
}
