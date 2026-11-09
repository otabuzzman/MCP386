import SwiftUI

struct BadgeModfier: ViewModifier {
    var iconName: String
    var color: Color
    var action: () -> Void

    @State private var trigger = false

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(trigger ? color.opacity(0.12) : .clear)
            )
            .scaleEffect(trigger ? 1.06 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: trigger)
            .overlay(alignment: .topTrailing) {
                Button {
                    action()
                    trigger = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        trigger = false
                    }
                } label: {
                    Image(systemName: iconName)
                        .background(Circle().fill(Color(.systemBackground)))
                        .foregroundColor(color)
                        .font(.title)
                }
                .alignmentGuide(.top) { d in d[VerticalAlignment.center] }
                .alignmentGuide(.trailing) { d in d[HorizontalAlignment.center] }
            }
    }
}

extension View {
    func badge(iconName: String = "ellipsis.circle.fill", color: Color = .accentColor, action: @escaping () -> Void) -> some View {
        self.modifier(BadgeModfier(iconName: iconName, color: color, action: action))
    }
}

#Preview {
    @Previewable @State var index = 0
    
    let value = [
        "CAFEBABE",
        "DEADC0DE",
    ]
    
    Text(value[index])
        .frame(width: 200)
        .font(.title)
        .monospaced()
        .padding()
        .badge {
            index = (index + 1) % value.count
        }
}
