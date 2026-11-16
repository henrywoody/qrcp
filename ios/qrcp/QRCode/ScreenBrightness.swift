import UIKit

/// Temporarily turns the screen all the way up (and stops it auto-locking) while a QR code is being shown.
enum ScreenBrightness {
	private static var savedBrightness: CGFloat?

	static func boost() {
		guard savedBrightness == nil, let screen else { return }
		savedBrightness = screen.brightness
		screen.brightness = 1
		UIApplication.shared.isIdleTimerDisabled = true
	}

	static func restore() {
		if let savedBrightness, let screen {
			screen.brightness = savedBrightness
		}
		savedBrightness = nil
		UIApplication.shared.isIdleTimerDisabled = false
	}

	private static var screen: UIScreen? {
		let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
		return (scenes.first { $0.activationState == .foregroundActive } ?? scenes.first)?.screen
	}
}
