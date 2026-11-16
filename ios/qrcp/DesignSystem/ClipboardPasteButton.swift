import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Apple's system paste button (`UIPasteControl`), dressed as a white keycap. Unlike reading `UIPasteboard` in code,
/// it pastes without the "Allow Paste?" prompt, and it greys itself out when there's no text to paste. Its label and
/// font are fixed by the system; the colors and the frame around it are ours.
struct ClipboardPasteButton: View {
	let onPaste: (String) -> Void

	var body: some View {
		PasteControl(onPaste: onPaste)
			.padding(Metrics.border)
			.frame(maxWidth: .infinity, minHeight: 50, maxHeight: 50)
			.stickerCard(cornerRadius: 14, shadow: CGSize(width: 0, height: 4))
	}
}

private struct PasteControl: UIViewRepresentable {
	let onPaste: (String) -> Void

	func makeUIView(context: Context) -> PasteTargetView {
		PasteTargetView(onPaste: onPaste)
	}

	func updateUIView(_ view: PasteTargetView, context: Context) {
		view.onPaste = onPaste
	}
}

private final class PasteTargetView: UIView {
	var onPaste: (String) -> Void

	init(onPaste: @escaping (String) -> Void) {
		self.onPaste = onPaste
		super.init(frame: .zero)

		pasteConfiguration = UIPasteConfiguration(acceptableTypeIdentifiers: [UTType.plainText.identifier])

		let configuration = UIPasteControl.Configuration()
		configuration.displayMode = .iconAndLabel
		configuration.cornerStyle = .fixed
		configuration.cornerRadius = 11
		configuration.baseBackgroundColor = .white
		configuration.baseForegroundColor = UIColor(red: 0x12 / 255, green: 0x12 / 255, blue: 0x12 / 255, alpha: 1)

		let control = UIPasteControl(configuration: configuration)
		control.target = self
		control.translatesAutoresizingMaskIntoConstraints = false
		addSubview(control)
		NSLayoutConstraint.activate([
			control.leadingAnchor.constraint(equalTo: leadingAnchor),
			control.trailingAnchor.constraint(equalTo: trailingAnchor),
			control.topAnchor.constraint(equalTo: topAnchor),
			control.bottomAnchor.constraint(equalTo: bottomAnchor),
		])
	}

	@available(*, unavailable)
	required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

	override func paste(itemProviders: [NSItemProvider]) {
		guard let provider = itemProviders.first(where: { $0.canLoadObject(ofClass: NSString.self) }) else { return }
		_ = provider.loadObject(ofClass: NSString.self) { [weak self] object, _ in
			guard let string = (object as? NSString).map(String.init) else { return }
			Task { @MainActor in self?.onPaste(string) }
		}
	}
}
