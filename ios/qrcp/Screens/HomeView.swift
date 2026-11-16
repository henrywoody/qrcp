import SwiftUI

struct HomeView: View {
	var body: some View {
		GeometryReader { proxy in
			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					Lockup()

					hero
						.padding(.top, 30)

					// The steps float midway between the hero and the bottom-anchored actions.
					Spacer(minLength: 32)
					HowItWorks()
					Spacer(minLength: 28)

					actions
				}
				.padding(.horizontal, Metrics.screenPadding)
				.padding(.top, 12)
				.padding(.bottom, 16)
				.frame(minHeight: proxy.size.height, alignment: .top)
			}
			.scrollBounceBehavior(.basedOnSize)
		}
		.background(Color.lilac.ignoresSafeArea())
		.toolbar(.hidden, for: .navigationBar)
	}

	private var hero: some View {
		VStack(alignment: .leading, spacing: 0) {
			VStack(alignment: .leading, spacing: 14) {
				headlineRow(key: "C", fill: .bubblegum, word: "here.")
				headlineRow(key: "V", fill: .mint, word: "there.")
			}
			.accessibilityElement(children: .ignore)
			.accessibilityLabel("Copy here. Paste there.")
			.accessibilityAddTraits(.isHeader)

			Text("Text between devices by QR code. No sign-up, nothing uploaded.")
				.font(.dmSans(15, .medium))
				.lineSpacing(3)
				.padding(.top, 18)
		}
	}

	private func headlineRow(key: String, fill: Color, word: String) -> some View {
		HStack(spacing: 6) {
			Keycap(label: "⌘")
			Keycap(label: key, fill: fill)
			Text(word)
				.font(.unbounded(32, relativeTo: .largeTitle))
				.kerning(-0.3)
				.padding(.leading, 6)
				.lineLimit(1)
				.minimumScaleFactor(0.7)
		}
	}

	private var actions: some View {
		VStack(spacing: 14) {
			NavigationLink(value: Route.paste) {
				ActionCardLabel(title: "Paste", subtitle: "Turn text into a QR code", systemImage: "doc.on.clipboard")
			}
			.buttonStyle(.actionCard(.bubblegum))

			NavigationLink(value: Route.copy) {
				ActionCardLabel(title: "Copy", subtitle: "Scan a code to grab its text", systemImage: "qrcode.viewfinder")
			}
			.buttonStyle(.actionCard(.mint))
		}
	}
}

private struct ActionCardLabel: View {
	let title: String
	let subtitle: String
	let systemImage: String

	var body: some View {
		HStack(spacing: 12) {
			Image(systemName: systemImage)
				.font(.system(size: 20, weight: .semibold))
				.frame(width: 44, height: 44)
				.stickerCard(cornerRadius: 12)

			VStack(alignment: .leading, spacing: 2) {
				Text(title)
					.font(.unbounded(17, relativeTo: .headline))
				Text(subtitle)
					.font(.dmSans(13, .bold, relativeTo: .subheadline))
			}
			.multilineTextAlignment(.leading)

			Spacer(minLength: 0)
		}
		.padding(.vertical, 12)
		.padding(.horizontal, 14)
		.frame(maxWidth: .infinity)
	}
}

private extension ButtonStyle where Self == KeyButtonStyle {
	static func actionCard(_ fill: Color) -> KeyButtonStyle {
		KeyButtonStyle(fill: fill, cornerRadius: 20, shadow: CGSize(width: 4, height: 4))
	}
}

private struct HowItWorks: View {
	var body: some View {
		VStack(alignment: .leading, spacing: 12) {
			Text("HOW IT WORKS")
				.font(.dmSans(12, .extraBold, relativeTo: .caption))
				.kerning(1)
				.accessibilityAddTraits(.isHeader)

			HStack(alignment: .top, spacing: 12) {
				Step(number: "1", fill: .bubblegum, verb: "Paste", rest: "text on one device")
				Step(number: "2", fill: .lemon, verb: "Scan", rest: "the code with your other device")
				Step(number: "3", fill: .mint, verb: "Copy", rest: "the text and you’re done")
			}
		}
	}

	private struct Step: View {
		let number: String
		let fill: Color
		let verb: String
		let rest: String

		var body: some View {
			VStack(alignment: .leading, spacing: 10) {
				Keycap(label: number, fill: fill, size: 34, borderWidth: 2.5, shadowHeight: 3)
					.accessibilityHidden(true)
				Text("\(Text(verb).font(.dmSans(13, .extraBold, relativeTo: .footnote))) \(rest)")
					.font(.dmSans(13, .medium, relativeTo: .footnote))
					.lineSpacing(1.5)
			}
			.frame(maxWidth: .infinity, alignment: .leading)
			.accessibilityElement(children: .combine)
		}
	}
}

#Preview {
	NavigationStack { HomeView() }
}
