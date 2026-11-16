import SwiftUI

/// The "keycap" button: a flat color with an ink outline sitting on a hard shadow. Pressing pushes it down onto the
/// shadow, with a light tap of haptic feedback, like pressing a key.
struct KeyButtonStyle: ButtonStyle {
	var fill: Color = .white
	var cornerRadius: CGFloat = 14
	var shadow = CGSize(width: 0, height: 4)

	func makeBody(configuration: Configuration) -> some View {
		KeyButtonBody(configuration: configuration, fill: fill, cornerRadius: cornerRadius, shadow: shadow)
	}
}

private struct KeyButtonBody: View {
	let configuration: ButtonStyleConfiguration
	let fill: Color
	let cornerRadius: CGFloat
	let shadow: CGSize

	@Environment(\.isEnabled) private var isEnabled

	var body: some View {
		let pressed = configuration.isPressed && isEnabled
		let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

		configuration.label
			.foregroundStyle(Color.ink)
			.background(shape.fill(fill))
			.overlay(shape.strokeBorder(Color.ink, lineWidth: Metrics.border))
			.offset(pressed ? shadow : .zero)
			.background(shape.fill(Color.ink).offset(shadow))
			.opacity(isEnabled ? 1 : 0.45)
			.contentShape(shape)
			.animation(.easeOut(duration: 0.08), value: pressed)
			.sensoryFeedback(.impact(flexibility: .solid, intensity: 0.5), trigger: pressed) { _, isPressed in isPressed }
	}
}

/// The regular-sized action button used across screens ("Edit", "Copy text", ...).
struct KeyButtonLabel: View {
	let title: String
	let systemImage: String
	var large = false

	var body: some View {
		HStack(spacing: 8) {
			Image(systemName: systemImage)
				.font(.system(size: large ? 17 : 16, weight: .bold))
			Text(title)
				.font(.dmSans(large ? 16 : 15, .extraBold))
		}
		.lineLimit(1)
		.minimumScaleFactor(0.8)
		.padding(.horizontal, 12)
		.frame(maxWidth: .infinity, minHeight: large ? 54 : 50)
	}
}

extension ButtonStyle where Self == KeyButtonStyle {
	static func key(_ fill: Color = .white, large: Bool = false) -> KeyButtonStyle {
		KeyButtonStyle(fill: fill, cornerRadius: large ? 16 : 14, shadow: CGSize(width: 0, height: large ? 5 : 4))
	}
}
