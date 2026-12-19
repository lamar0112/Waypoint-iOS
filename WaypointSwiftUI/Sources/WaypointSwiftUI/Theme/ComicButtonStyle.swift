import SwiftUI

// MARK: - Knapp

/// En tykk tegneserieknapp som «trykkes ned» på skyggen sin når man trykker på den.
struct ComicButtonStyle: ButtonStyle {
    let fill: Color

    func makeBody(configuration: Configuration) -> some View {
        ComicButton(configuration: configuration, fill: fill)
    }

    /// En egen visning, så vi kan lese `isEnabled` fra environment
    private struct ComicButton: View {
        let configuration: ButtonStyleConfiguration
        let fill: Color

        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            let isPressed: Bool = configuration.isPressed

            configuration.label
                .font(.headline.weight(.heavy))
                .foregroundStyle(Color.inkOnColor)
                .multilineTextAlignment(.center)
                .padding(.vertical, 14)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity)
                .background(isEnabled ? fill : Color.gray.opacity(0.35), in: Capsule())
                .overlay {
                    Capsule().strokeBorder(Color.ink, lineWidth: ComicStyle.outlineWidth)
                }
                .background {
                    Capsule()
                        .fill(Color.ink)
                        .offset(y: isPressed ? 0 : ComicStyle.shadowOffset)
                }
                .offset(y: isPressed ? ComicStyle.shadowOffset : 0)
                .animation(.spring(duration: 0.15), value: isPressed)
        }
    }
}

extension ButtonStyle where Self == ComicButtonStyle {
    static func comic(_ fill: Color = .waypointOrange) -> ComicButtonStyle {
        ComicButtonStyle(fill: fill)
    }
}
