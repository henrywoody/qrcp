import SwiftUI

// The "Pop Keys" palette, shared with the web app (web/src/index.css).
extension Color {
	nonisolated static let ink = Color(hex: 0x121212)
	nonisolated static let lilac = Color(hex: 0xEEE8FF)
	nonisolated static let bubblegum = Color(hex: 0xFF8FCF)
	nonisolated static let lemon = Color(hex: 0xFFE14D)
	nonisolated static let mint = Color(hex: 0x6EF0B5)
	nonisolated static let periwinkle = Color(hex: 0x8FA2FF)
	nonisolated static let placeholder = Color(hex: 0x6B6B75)
	nonisolated static let secondaryInk = Color(hex: 0x55555E)

	nonisolated init(hex: UInt32) {
		self.init(
			.sRGB,
			red: Double((hex >> 16) & 0xFF) / 255,
			green: Double((hex >> 8) & 0xFF) / 255,
			blue: Double(hex & 0xFF) / 255,
		)
	}
}

/// Bundled fonts (see Resources/Fonts and Support/Info.plist).
extension Font {
	enum DMSansWeight: String {
		case regular = "DMSans-Regular"
		case medium = "DMSans-Medium"
		case bold = "DMSans-Bold"
		case extraBold = "DMSans-ExtraBold"
	}

	/// Unbounded: the chunky display face for titles and keycaps.
	static func unbounded(_ size: CGFloat, bold: Bool = false, relativeTo style: TextStyle = .title) -> Font {
		.custom(bold ? "Unbounded-Bold" : "Unbounded-ExtraBold", size: size, relativeTo: style)
	}

	/// DM Sans: everything people actually read.
	static func dmSans(_ size: CGFloat, _ weight: DMSansWeight = .regular, relativeTo style: TextStyle = .body) -> Font {
		.custom(weight.rawValue, size: size, relativeTo: style)
	}
}

enum Metrics {
	static let border: CGFloat = 3
	static let screenPadding: CGFloat = 20
}

extension View {
	/// The standard screen frame: lilac background, side gutters, content pinned to the top.
	func screenChrome() -> some View {
		padding(.horizontal, Metrics.screenPadding)
			.padding(.top, 12)
			.padding(.bottom, 16)
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
			.background(Color.lilac.ignoresSafeArea())
			.toolbar(.hidden, for: .navigationBar)
	}

	/// A flat "sticker" surface: fill, ink outline and a hard offset shadow.
	func stickerCard(fill: Color = .white, cornerRadius: CGFloat = 22, shadow: CGSize = .zero) -> some View {
		let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
		return background(shape.fill(fill))
			.overlay(shape.strokeBorder(Color.ink, lineWidth: Metrics.border))
			.background(shape.fill(Color.ink).offset(shadow))
	}
}
