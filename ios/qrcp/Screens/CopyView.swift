import PhotosUI
import SwiftUI
import UIKit

struct CopyView: View {
	@Environment(\.dismiss) private var dismiss
	@Environment(\.openURL) private var openURL

	@State private var result: String?
	@State private var cameraStatus: CameraStatus = .starting
	/// Bumped to restart the camera after "Scan again".
	@State private var scanSession = 0
	@State private var copied = false
	@State private var copyFailed = false
	@State private var photo: PhotosPickerItem?
	@State private var imageHasNoCode = false
	@State private var successFeedback = 0

	var body: some View {
		GeometryReader { proxy in
			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					PageHeader(title: "Copy") { dismiss() }

					viewfinder
						.padding(.top, 18)

					card
						.padding(.top, 18)

					if imageHasNoCode {
						note("No QR code found in that image. Try a sharper, closer screenshot.")
					}
					if copyFailed {
						note("Couldn’t reach the clipboard. Long-press the text above to copy it.")
					}

					Spacer(minLength: 24)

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
		.sensoryFeedback(.success, trigger: successFeedback)
		.onChange(of: photo) { _, item in
			guard let item else { return }
			Task { await scan(item) }
		}
	}

	// MARK: Viewfinder

	private var viewfinder: some View {
		ZStack {
			Color.ink

			ScannerPlaceholder()
				.opacity(0.25)

			if result == nil {
				QRScannerView(onCode: found, onStatusChange: { cameraStatus = $0 })
					.id(scanSession)
					.opacity(cameraStatus == .running ? 1 : 0)
			}

			ViewfinderCorners()

			if result == nil, cameraStatus == .denied || cameraStatus == .unavailable {
				cameraProblem
			}
		}
		.aspectRatio(1, contentMode: .fit)
		.clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
		.overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.ink, lineWidth: Metrics.border))
		.accessibilityElement(children: .contain)
		.accessibilityLabel("Camera viewfinder")
	}

	private var cameraProblem: some View {
		VStack(spacing: 14) {
			Image(systemName: "video.slash.fill")
				.font(.system(size: 28, weight: .bold))
				.foregroundStyle(Color.bubblegum)
			Text(cameraStatus == .denied ? "Camera access is off" : "Camera unavailable")
				.font(.unbounded(16, bold: true, relativeTo: .headline))
				.foregroundStyle(.white)
			if cameraStatus == .denied, let settings = URL(string: UIApplication.openSettingsURLString) {
				Button {
					openURL(settings)
				} label: {
					Text("Open Settings")
						.font(.dmSans(15, .extraBold))
						.padding(.horizontal, 16)
						.frame(minHeight: 44)
				}
				.buttonStyle(KeyButtonStyle(cornerRadius: 12, shadow: .zero))
			}
		}
		.padding(24)
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.background(Color.ink.opacity(0.88))
	}

	// MARK: Card

	@ViewBuilder
	private var card: some View {
		if let result {
			VStack(alignment: .leading, spacing: 4) {
				Text("Found text")
					.font(.dmSans(12, .extraBold, relativeTo: .caption))
				Text(result)
					.font(.dmSans(17, .extraBold))
					.lineSpacing(2)
					.textSelection(.enabled)
					.frame(maxWidth: .infinity, alignment: .leading)
			}
			.padding(.vertical, 12)
			.padding(.horizontal, 14)
			.stickerCard(cornerRadius: 18)
			.overlay(alignment: .topTrailing) {
				if copied {
					CopiedBadge()
						.offset(x: 8, y: -18)
						.transition(.scale(scale: 0.4).combined(with: .opacity))
				}
			}
		} else {
			VStack(alignment: .leading, spacing: 4) {
				Text(cardLabel)
					.font(.dmSans(12, .extraBold, relativeTo: .caption))
				Text(cardText)
					.font(.dmSans(17, .extraBold))
					.lineSpacing(2)
					.frame(maxWidth: .infinity, alignment: .leading)
			}
			.padding(.vertical, 12)
			.padding(.horizontal, 14)
			.stickerCard(cornerRadius: 18)
			.accessibilityElement(children: .combine)
		}
	}

	private var cardLabel: String {
		switch cameraStatus {
		case .denied: "No camera access"
		case .unavailable: "No camera"
		case .starting, .running: "Scanning"
		}
	}

	private var cardText: String {
		switch cameraStatus {
		case .denied: "Turn on camera access for qrcp in Settings, or scan a screenshot instead."
		case .unavailable: "This device has no camera to scan with. Scan a screenshot instead."
		case .starting, .running: "Point your camera at a qrcp code."
		}
	}

	private func note(_ message: String) -> some View {
		Text(message)
			.font(.dmSans(14, .medium, relativeTo: .callout))
			.padding(.top, 14)
	}

	// MARK: Actions

	@ViewBuilder
	private var actions: some View {
		if result != nil {
			VStack(spacing: 6) {
				Button(action: copy) {
					KeyButtonLabel(title: copied ? "Copy again" : "Copy text", systemImage: "doc.on.doc", large: true)
				}
				.buttonStyle(.key(.bubblegum, large: true))

				Button(action: scanAgain) {
					Text("Scan again")
						.font(.dmSans(15, .extraBold))
						.foregroundStyle(Color.ink)
						.frame(maxWidth: .infinity, minHeight: 44)
				}
				.buttonStyle(.plain)
			}
		} else {
			PhotosPicker(selection: $photo, matching: .images) {
				KeyButtonLabel(title: "Scan an image instead", systemImage: "photo")
			}
			.buttonStyle(.key())
		}
	}

	// MARK: Behavior

	private func found(_ text: String) {
		result = text
		imageHasNoCode = false
		successFeedback += 1
	}

	private func copy() {
		guard let result else { return }
		UIPasteboard.general.string = result
		copyFailed = UIPasteboard.general.string != result
		withAnimation(.spring(response: 0.25, dampingFraction: 0.55)) { copied = !copyFailed }
	}

	private func scanAgain() {
		result = nil
		copied = false
		copyFailed = false
		cameraStatus = .starting
		scanSession += 1
	}

	private func scan(_ item: PhotosPickerItem) async {
		photo = nil
		guard let data = try? await item.loadTransferable(type: Data.self) else {
			imageHasNoCode = true
			return
		}
		let text = await Task.detached { QRCodeReader.firstCode(inImageData: data) }.value
		if let text {
			found(text)
		} else {
			imageHasNoCode = true
		}
	}
}

/// Rounded scanner corners, drawn on a 240-unit grid like the web app's viewfinder.
private struct ViewfinderCorners: View {
	var body: some View {
		GeometryReader { proxy in
			let s = proxy.size.width / 240
			Path { p in
				func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }
				p.move(to: point(48, 74))
				p.addLine(to: point(48, 60))
				p.addQuadCurve(to: point(60, 48), control: point(48, 48))
				p.addLine(to: point(74, 48))

				p.move(to: point(166, 48))
				p.addLine(to: point(180, 48))
				p.addQuadCurve(to: point(192, 60), control: point(192, 48))
				p.addLine(to: point(192, 74))

				p.move(to: point(192, 166))
				p.addLine(to: point(192, 180))
				p.addQuadCurve(to: point(180, 192), control: point(192, 192))
				p.addLine(to: point(166, 192))

				p.move(to: point(74, 192))
				p.addLine(to: point(60, 192))
				p.addQuadCurve(to: point(48, 180), control: point(48, 192))
				p.addLine(to: point(48, 166))
			}
			.stroke(Color.bubblegum, style: StrokeStyle(lineWidth: 7 * s, lineCap: .round, lineJoin: .round))
		}
		.allowsHitTesting(false)
		.accessibilityHidden(true)
	}
}

/// Faint QR shapes shown behind the viewfinder while the camera is off or starting.
private struct ScannerPlaceholder: View {
	var body: some View {
		Canvas { context, size in
			let s = size.width / 240
			func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> Path {
				Path(roundedRect: CGRect(x: x * s, y: y * s, width: w * s, height: h * s), cornerRadius: r * s)
			}
			for (x, y) in [(80.0, 80.0), (130, 80), (80, 130)] {
				context.fill(box(x, y, 26, 26, 4), with: .color(.white))
				context.fill(box(x + 4, y + 4, 18, 18, 2), with: .color(.ink))
				context.fill(box(x + 8, y + 8, 10, 10, 1), with: .color(.white))
			}
			context.fill(box(118, 122, 8, 8, 2), with: .color(.white))
			context.fill(box(134, 134, 8, 16, 2), with: .color(.white))
			context.fill(box(146, 122, 10, 8, 2), with: .color(.white))
		}
		.accessibilityHidden(true)
	}
}

#Preview {
	NavigationStack { CopyView() }
}
