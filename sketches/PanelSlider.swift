import SwiftUI

struct PanelSlider<Upper: View, Lower: View>: View {
    var snapOnEnd = true
    @ViewBuilder let upper: () -> Upper
    @ViewBuilder let lower: () -> Lower

    @State private var thisVisibleFraction: CGFloat = 0  // 0: hidden, 1: visible
    @State private var pastVisibleFraction: CGFloat = 0

    @State private var panelHeight: CGFloat = 0
    private var panelOffset: CGFloat {
        -panelHeight + panelHeight * thisVisibleFraction
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                upper()
                    .background {
                        GeometryReader { geometry in
                            Color.clear
                                .onAppear {
                                    withAnimation(.default.delay(1)) {
                                        panelHeight = geometry.size.height
                                    }
                                }
                        }
                    }
                lower()
            }
            .frame(height: geometry.size.height - panelOffset)
            .offset(y: panelOffset)
            .gesture(panelDragGesture)
        }
    }

    private var panelDragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                thisVisibleFraction = pastVisibleFraction + value.translation.height / panelHeight
            }
            .onEnded { value in
                withAnimation(.spring(response: 0.32)) {
                    if snapOnEnd {
                        let height = value.predictedEndTranslation.height
                        if height > 100 {
                            thisVisibleFraction = 1  // swipe down
                        } else if height < -100 {
                            thisVisibleFraction = 0  // swipe up
                        } else {
                            thisVisibleFraction = thisVisibleFraction > 0.5 ? 1 : 0  // snap to nearest state
                        }
                    } else {
                        if thisVisibleFraction > 1 {
                            thisVisibleFraction = 1  // swipe down
                        } else if thisVisibleFraction < 0 {
                            thisVisibleFraction = 0  // swipe up
                        }
                    }
                }
                pastVisibleFraction = thisVisibleFraction
            }
    }
}

private struct UpperPanel: View {
    var body: some View {
        VStack {
            Text("Upper Panel")
                .font(.title2.bold())
            Spacer()
            Text("Swipe up to hide")
                .font(.caption)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .background(Color.accentColor)
        .foregroundStyle(.white)
    }
}

private struct LowerTitle: View {
    var body: some View {
        HStack {
            Text("Lower Panel")
                .font(.title2.bold())
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(height: 70)
        .background(.blue)
        .foregroundStyle(.white)
    }
}

private struct LowerItems: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(0..<100, id: \.self) { index in
                    Text("Element \(index)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(index.isMultiple(of: 2) ? .gray.opacity(0.08) : .clear)
                }
            }
        }
    }
}

#Preview {
    PanelSlider(snapOnEnd: true) {
        UpperPanel()
    } lower: {
        VStack {
            LowerTitle()
            LowerItems()
        }
    }
}
