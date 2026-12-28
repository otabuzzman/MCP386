import SwiftUI

import Free86

struct ContentView: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @Environment(\.globalLayoutBucket) var layoutBucket

    @State private var registersHeight: CGFloat = 0
    var registersOffset: CGFloat {
        -registersHeight + registersHeight * thisVisibleFraction
    }
    @State private var thisVisibleFraction: CGFloat = 0  // 0: hidden, 1: visible
    @State private var pastVisibleFraction: CGFloat = 0

    @State private var width: CGFloat = 834

    @FocusState var inspectorFieldInFocus: InspectorPanel.Field?

    var body: some View {
        @Bindable var panels = panels
        GeometryReader { proxy in
            VStack {
                registersPanel
                    .disabled(panels.isExecuting)
                InspectorPanel(fieldInFocus: $inspectorFieldInFocus)
                    .disabled(panels.isExecuting)
                MnemonicPanel()
                    .disabled(panels.isExecuting)
                MemoryPanel()
            }
            .frame(height: proxy.size.height - registersOffset)
            .offset(y: registersOffset)
            .gesture(moveRegisters)
        }
        .clipped(antialiased: true)
        .padding(.horizontal, layoutBucket == .compact ? 4 : 12)
        /// measure container width and store in environment
        .environment(\.typography, .forWidth(width))
        .environment(\.globalLayoutBucket, GlobalLayoutBucket(width: width))
        .onGeometryChange(for: CGFloat.self) {
            $0.size.width
        } action: {
            width = $0
        }
    }

    private var registersPanel: some View {
        VStack(spacing: 0) {
            RegistersPanel(fieldInFocus: $inspectorFieldInFocus)
        }
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear {
                        withAnimation(.default.delay(1)) {
                            registersHeight = proxy.size.height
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

/// a kind of substitute for a finer size class
enum GlobalLayoutBucket: Comparable, Equatable {
    case impractical  // e.g. due to resizable apps
    case compact  // comparable to size class
    case semiRegular  // some compact, some regular (e.g. iPad mini)
    case regular  // comparable to size class

    init(width: CGFloat) {
        switch width {
        case ..<500:
            self = .impractical
        case ..<756:
            self = .compact
        case ..<800:
            self = .semiRegular
        default:
            self = .regular
        }
    }
}

extension EnvironmentValues {
    @Entry var globalLayoutBucket: GlobalLayoutBucket = .impractical
}
