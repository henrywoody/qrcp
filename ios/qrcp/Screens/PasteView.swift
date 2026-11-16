import SwiftUI
import UIKit

struct PasteView: View {
	@Environment(\.dismiss) private var dismiss
	@State private var text = ""
	/// The code on screen, and the exact text it was made from (so the two can never disagree).
	@State private var code: (text: String, image: UIImage)?
	@State private var tooLong = false

	var body: some View {
		VStack(alignment: .leading, spacing: 0) {
			PageHeader(title: "Paste") { dismiss() }

			if let code {
				CodeView(
					text: code.text,
					code: code.image,
					onEdit: { self.code = nil },
					onNew: {
						text = ""
						self.code = nil
					},
				)
			} else {
				InputView(text: $text, tooLong: tooLong, onSubmit: makeCode)
			}
		}
		.screenChrome()
		.onChange(of: text) { tooLong = false }
	}

	private func makeCode() {
		if let image = QRCodeGenerator.image(for: text) {
			code = (text, image)
		} else {
			tooLong = true
		}
	}
}

// MARK: - Input

private struct InputView: View {
	@Binding var text: String
	let tooLong: Bool
	let onSubmit: () -> Void

	@FocusState private var focused: Bool

	var body: some View {
		VStack(alignment: .leading, spacing: 18) {
			VStack(alignment: .trailing, spacing: 0) {
				ZStack(alignment: .topLeading) {
					if text.isEmpty {
						Text("Type or paste text…")
							.font(.dmSans(17, .medium))
							.foregroundStyle(Color.placeholder)
							.padding(.horizontal, 16)
							.padding(.top, 16)
							.allowsHitTesting(false)
					}
					TextEditor(text: $text)
						.font(.dmSans(17, .medium))
						.scrollContentBackground(.hidden)
						.focused($focused)
						.padding(.horizontal, 11)
						.padding(.top, 8)
						.accessibilityLabel("Text to turn into a QR code")
				}
				.frame(minHeight: 220)

				Text("\(text.count) \(text.count == 1 ? "character" : "characters")")
					.font(.dmSans(12, .bold, relativeTo: .caption))
					.foregroundStyle(Color.secondaryInk)
					.padding(.horizontal, 16)
					.padding(.bottom, 12)
			}
			.stickerCard(shadow: CGSize(width: 6, height: 6))

			if tooLong {
				Text("That’s too much text for one QR code. Try trimming it down.")
					.font(.dmSans(14, .medium, relativeTo: .callout))
			}

			HStack(spacing: 12) {
				ClipboardPasteButton { text = $0 }

				Button {
					focused = false
					onSubmit()
				} label: {
					KeyButtonLabel(title: "Make QR", systemImage: "qrcode")
				}
				.buttonStyle(.key(.bubblegum))
				.disabled(text.isEmpty)
			}
		}
		.padding(.top, 18)
		.onAppear { focused = text.isEmpty }
	}
}

// MARK: - Code

private struct CodeView: View {
	let text: String
	let code: UIImage
	let onEdit: () -> Void
	let onNew: () -> Void

	@Environment(\.scenePhase) private var scenePhase

	var body: some View {
		VStack(alignment: .leading, spacing: 0) {
			Image(uiImage: code)
				.interpolation(.none)
				.resizable()
				.aspectRatio(1, contentMode: .fit)
				.padding(26)
				.stickerCard(shadow: CGSize(width: 6, height: 6))
				.accessibilityLabel("QR code of your text")
				.padding(.top, 18)

			TextSticker(label: "Your text", text: text)
				.padding(.top, 22)

			Spacer(minLength: 28)

			HStack(spacing: 12) {
				Button(action: onEdit) {
					KeyButtonLabel(title: "Edit", systemImage: "pencil")
				}
				.buttonStyle(.key())

				Button(action: onNew) {
					KeyButtonLabel(title: "New", systemImage: "plus")
				}
				.buttonStyle(.key(.periwinkle))
			}
		}
		// Max brightness and no auto-lock while the code is on screen, so the other device can read it easily.
		.onAppear { ScreenBrightness.boost() }
		.onDisappear { ScreenBrightness.restore() }
		.onChange(of: scenePhase) { _, phase in
			if phase == .active { ScreenBrightness.boost() } else { ScreenBrightness.restore() }
		}
	}
}

#Preview {
	NavigationStack { PasteView() }
}
