import SwiftUI

import Free86

struct ContentView: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @Environment(\.horizontalSizeClass) var sizeClass

    @State private var registersHeight: CGFloat = 0
    var registersOffset: CGFloat {
        -registersHeight + registersHeight * thisVisibleFraction
    }
    @State private var thisVisibleFraction: CGFloat = 0  // 0: hidden, 1: visible
    @State private var pastVisibleFraction: CGFloat = 0

    @State private var width: CGFloat = 834

    var body: some View {
        @Bindable var panels = panels
        GeometryReader { geometry in
            VStack {
                registersPanel
                InspectorPanel()
                MnemonicPanel()
                    .padding(.vertical, 8)
                MemoryPanel()
            }
            .frame(height: geometry.size.height - registersOffset)
            .offset(y: registersOffset)
            .gesture(moveRegisters)
        }
        .clipped(antialiased: true)
        .padding(.horizontal, sizeClass == .compact ? 4 : 12)
        /// measure container width and store in environment
        .environment(\.typography, .forWidth(width))
        .onGeometryChange(for: CGFloat.self) {
            $0.size.width
        } action: {
            width = $0
        }
    }

    private var registersPanel: some View {
        VStack(spacing: 0) {
            RegistersPanel()
        }
        .background {
            GeometryReader { geometry in
                Color.clear
                    .onAppear {
                        withAnimation(.default.delay(1)) {
                            registersHeight = geometry.size.height
                        } completion: {
                            Task { try? await appFsm.transition(event: .FNI) }
                        }
                    }
            }
        }
    }

    private var moveRegisters: some Gesture {
        DragGesture()
            .onChanged { value in
                thisVisibleFraction = pastVisibleFraction + value.translation.height / registersHeight
            }
            .onEnded { value in
                withAnimation(.spring(response: 0.32)) {
                    if thisVisibleFraction > 1 {
                        thisVisibleFraction = 1
                    } else if thisVisibleFraction < 0 {
                        thisVisibleFraction = 0
                    }
                }
                pastVisibleFraction = thisVisibleFraction
            }
    }
}
