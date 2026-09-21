import SwiftUI

import Free86

/// hack to run code once after app start which crashes app when called in init()
fileprivate var started = false

struct ContentView: View {
    @State var appFsm = Fsm(startWithState: .SBM)

    @Environment(Device.self) var device

    /// registers panel
    @State var registerInFocus: RegistersPanel.Name?

    @State var registersHeight: CGFloat = 0
    var registersOffset: CGFloat {
        -registersHeight + registersHeight * thisVisibleFraction
    }
    @State var thisVisibleFraction: CGFloat = 0  // 0: hidden, 1: visible
    @State var pastVisibleFraction: CGFloat = 0

    /// inspector panel
    @State var upper: DWord = 0
    @State var lower: DWord = 0

    /// memory panel
    @State var memoryAdddressInFocus: DWord?
    @State var scrollToMemoryAdddress: DWord = 0

    // init() {
    //     appFsm.push(parameter: device)  // crashes app
    //     try? appFsm.transition(event: .UME)
    // }

    var body: some View {
        GeometryReader { geometry in
            VStack {
                registersPanel
                inspectorPanel
                memoryPanel
            }
            .frame(height: geometry.size.height - registersOffset)
            .offset(y: registersOffset)
            .gesture(moveRegisters)
        }
        .clipped(antialiased: true)
        .onAppear {
            if started { return }
            defer { started = true }
            appFsm.push(parameter: device)  // crashes app in init()
            try? appFsm.transition(event: .UME)
        }
    }

    private var registersPanel: some View {
        VStack(spacing: 0) {
            RegistersPanel(
                selectedRegister: $registerInFocus
            )
        }
        .background {
            GeometryReader { geometry in
                Color.clear
                    .onAppear {
                        withAnimation(.default.delay(1)) {
                            registersHeight = geometry.size.height
                        }
                    }
            }
        }
    }

    private var inspectorPanel: some View {
        InspectorPanel(
            upper: $upper,
            lower: $lower
        )
    }

    private var memoryPanel: some View {
        MemoryPanel(
            selectedAddress: $memoryAdddressInFocus
        )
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
