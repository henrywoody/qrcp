import SwiftUI

/// Icon + "qrcp" wordmark.
struct Lockup: View {
	var body: some View {
		HStack(spacing: 9) {
			Image("Logo")
				.resizable()
				.frame(width: 32, height: 32)
			Text("qrcp")
				.font(.unbounded(21))
				.kerning(-0.4)
		}
		.accessibilityElement(children: .ignore)
		.accessibilityLabel("qrcp")
	}
}

/// A keyboard key, as used in the "⌘C here. ⌘V there." headline and the how-it-works steps.
struct Keycap: View {
	let label: String
	var fill: Color = .white
	var size: CGFloat = 56
	var borderWidth: CGFloat = Metrics.border
	var shadowHeight: CGFloat = 4

	var body: some View {
		let shape = RoundedRectangle(cornerRadius: size * 0.25, style: .continuous)
		Text(label)
			.font(.unbounded(size * 0.41, relativeTo: .body))
			.frame(width: size, height: size)
			.background(shape.fill(fill))
			.overlay(shape.strokeBorder(Color.ink, lineWidth: borderWidth))
			.background(shape.fill(Color.ink).offset(y: shadowHeight))
			.dynamicTypeSize(...DynamicTypeSize.xxLarge)
	}
}

/// Back key + page title.
struct PageHeader: View {
	let title: String
	let onBack: () -> Void

	var body: some View {
		HStack(spacing: 12) {
			Button(action: onBack) {
				Image(systemName: "arrow.left")
					.font(.system(size: 17, weight: .heavy))
					.frame(width: 44, height: 44)
			}
			.buttonStyle(KeyButtonStyle(cornerRadius: 12))
			.accessibilityLabel("Back")

			Text(title)
				.font(.unbounded(22))
				.accessibilityAddTraits(.isHeader)

			Spacer(minLength: 0)
		}
	}
}

/// The tilted yellow note that shows a snippet of text.
struct TextSticker: View {
	let label: String
	let text: String

	var body: some View {
		VStack(alignment: .leading, spacing: 2) {
			Text(label)
				.font(.dmSans(12, .extraBold, relativeTo: .caption))
			Text(text)
				.font(.dmSans(15.5, .bold))
				.lineLimit(3)
		}
		.padding(.vertical, 10)
		.padding(.horizontal, 14)
		.stickerCard(fill: .lemon, cornerRadius: 14)
		.rotationEffect(.degrees(-2))
		.accessibilityElement(children: .combine)
	}
}

/// Small rotated "Copied!" pill.
struct CopiedBadge: View {
	var body: some View {
		HStack(spacing: 4) {
			Image(systemName: "checkmark")
				.font(.system(size: 12, weight: .black))
			Text("Copied!")
				.font(.dmSans(13, .extraBold, relativeTo: .caption))
		}
		.padding(.vertical, 4)
		.padding(.horizontal, 12)
		.stickerCard(fill: .mint, cornerRadius: 999)
		.rotationEffect(.degrees(8))
	}
}
