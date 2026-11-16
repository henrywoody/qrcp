import SwiftUI

@main
struct QrcpApp: App {
	var body: some Scene {
		WindowGroup {
			RootView()
				// The palette is fixed (lilac, ink, candy colors), so keep system UI like the keyboard in light mode to match.
				.preferredColorScheme(.light)
				.tint(.ink)
		}
	}
}

enum Route: Hashable {
	case paste
	case copy
}

struct RootView: View {
	@State private var path: [Route] = []

	var body: some View {
		NavigationStack(path: $path) {
			HomeView()
				.navigationDestination(for: Route.self) { route in
					switch route {
					case .paste: PasteView()
					case .copy: CopyView()
					}
				}
		}
	}
}
