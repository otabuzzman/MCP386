import SwiftUI

import Free86

/// hack to run code once after app start
fileprivate var started = false

struct ContentView: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @State var registersHeight: CGFloat = 0
    var registersOffset: CGFloat {
        -registersHeight + registersHeight * thisVisibleFraction
    }
    @State var thisVisibleFraction: CGFloat = 0  // 0: hidden, 1: visible
    @State var pastVisibleFraction: CGFloat = 0

    // init() {
    //     appFsm.push(parameter: device)  // crashes app
    //     appFsm.push(parameter: panels)
    //     try? appFsm.transition(event: .INT)
    // }

    var body: some View {
        @Bindable var panels = panels
        GeometryReader { geometry in
            VStack {
                registersPanel
                InspectorPanel()
                MnemonicPanel(
                    instructionAddress: panels.instructionAddress,
                    instruction: $panels.instruction
                )
                MemoryPanel(scrollToAddress: panels.scrollToMemoryAddress)
            }
            .frame(height: geometry.size.height - registersOffset)
            .offset(y: registersOffset)
            .gesture(moveRegisters)
        }
        .clipped(antialiased: true)
        .onAppear {
            /// hack to run code once after app start
            if started { return }
            defer { started = true }
            appFsm.push(parameter: device)  // crashes app in init()
            appFsm.push(parameter: panels)
            try? appFsm.transition(event: .INT)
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
                            appFsm.push(parameter: panels)
                            try? appFsm.transition(event: .FNT)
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
