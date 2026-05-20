import SwiftUI

struct ClickableButtonStyle: ButtonStyle {
    @State private var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1.0)
            .opacity(configuration.isPressed ? 0.7 : (isHovering ? 0.85 : 1.0))
            .onHover { hovering in
                isHovering = hovering
            }
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .animation(.easeInOut(duration: 0.12), value: isHovering)
            .contentShape(Rectangle())
    }
}

struct DialogButtonStyle: ButtonStyle {
    @State private var isHovering = false
    var isDestructive: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(backgroundColor(isPressed: configuration.isPressed))
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .onHover { hovering in
                withAnimation(.easeInOut(duration: 0.12)) {
                    isHovering = hovering
                }
            }
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }

    private func backgroundColor(isPressed: Bool) -> Color {
        if isDestructive {
            return isPressed ? Color.red.opacity(0.8) : Color.red
        }
        if isPressed {
            return Color.secondary.opacity(0.3)
        }
        return isHovering ? Color.secondary.opacity(0.2) : Color.secondary.opacity(0.12)
    }
}
