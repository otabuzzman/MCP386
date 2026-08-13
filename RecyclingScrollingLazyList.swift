import SwiftUI

/// https://nilcoalescing.com/blog/CustomLazyListInSwiftUI
struct RecyclingScrollingLazyList<ID: Hashable, Content: View>: View {
    let rowIDs: [ID]
    let rowHeight: CGFloat

    @ViewBuilder
    var content: (ID) -> Content

    var numberOfRows: Int { rowIDs.count }
    @State var visibleRange: Range<Int> = 0..<1

    struct RowData: Identifiable {
        var id: Int { fragmentID }
        let fragmentID: Int
        let index: Int
        let value: ID
    }

    var visibleRows: [RowData] {
        if rowIDs.isEmpty { return [] }
        let lowerBound = min(
            max(0, visibleRange.lowerBound),
            rowIDs.count - 1
        )
        let upperBound = max(
            min(rowIDs.count, visibleRange.upperBound),
            lowerBound + 1
        )
        let range = lowerBound..<upperBound
        let rowFragment = rowIDs[lowerBound..<upperBound]
        let rowData = zip(rowFragment, range).map { row in
            RowData(
                fragmentID: row.1 % range.count,
                index: row.1, value: row.0
            )
        }
        return rowData
    }

    var body: some View {
        ScrollView(.vertical) {
            OffsetLayout(
                totalRowCount: rowIDs.count,
                rowHeight: rowHeight
            ) {
                ForEach(visibleRows) { row in
                    content(row.value)
                        .layoutValue(
                            key: LayoutIndex.self, value: row.index
                        )
                }
            }
        }
        .onScrollGeometryChange(
            for: Range<Int>.self,
            of: { geo in
                self.computeVisibleRange(in: geo.visibleRect)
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
                    width: proposal.width, height: rowHeight
                )
            )
        }
    }
}

struct LayoutIndex: LayoutValueKey {
    static let defaultValue: Int = 0
}

#Preview("RecyclingScrollingLazyView") {
    @Previewable
    @State var rowIDs: [UInt32] = (0..<1024 * 1024).enumerated().map({ index, _ in UInt32(index) })

    RecyclingScrollingLazyList(rowIDs: rowIDs, rowHeight: 42) { id in
        HStack {
            PreviewRow(id: id)
        }
    }
}

struct PreviewRow: View {
    let id: UInt32
    @State private var text: String = ""

    var body: some View {
        TextField("\(String(format: "%08X", id))", text: $text)
            .font(Font.body.monospacedDigit())
            .onChange(of: id) { _, newID in
                self.text = ""
            }
    }
}
