import SwiftUI

import Free86

extension DWord: Identifiable {
    public var id: Self { self }
}

private struct SelectableModifier<T: Identifiable & Equatable>: ViewModifier {
    let value: T
    let selected: Binding<T?>
    var equality: (T, T?) -> Bool
    var action: ((Bool) -> Void)?

    func body(content: Content) -> some View {
        content
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(equality(value, selected.wrappedValue) ? Color.accentColor : .clear)
            )
            .onTapGesture {
                if equality(value, selected.wrappedValue) {
                    action?(false)
                } else {
                    withAnimation {
                        selected.wrappedValue = value
                    } completion: {
                        action?(true)
                    }
                }
           }
    }
}

extension View {
    func selectable<T>(value: T, selected: Binding<T?>, equality: @escaping (T, T?) -> Bool = { $0 == $1 }, action: ((Bool) -> Void)? = nil) -> some View where T: Identifiable & Equatable {
        self.modifier(SelectableModifier(value: value, selected: selected, equality: equality, action: action))
    }
}
