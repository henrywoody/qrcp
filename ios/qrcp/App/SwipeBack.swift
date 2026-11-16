import UIKit

// The screens hide the navigation bar to draw their own keycap back button, which also switches off UIKit's
// edge-swipe-to-go-back gesture. This turns it back on whenever there's a screen to go back to.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
	override open func viewDidLoad() {
		super.viewDidLoad()
		interactivePopGestureRecognizer?.delegate = self
	}

	public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
		viewControllers.count > 1
	}
}
