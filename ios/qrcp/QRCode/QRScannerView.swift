@preconcurrency import AVFoundation
import SwiftUI
import UIKit

enum CameraStatus: Equatable {
	case starting
	case running
	/// The user said no to camera access (or it's restricted).
	case denied
	/// No usable camera, e.g. in the Simulator.
	case unavailable
}

/// Live camera preview that reports the first QR code it sees. The camera runs while this view is on screen and stops
/// when it's removed.
struct QRScannerView: UIViewControllerRepresentable {
	var onCode: (String) -> Void
	var onStatusChange: (CameraStatus) -> Void

	func makeUIViewController(context: Context) -> QRScannerViewController {
		let controller = QRScannerViewController()
		controller.onCode = onCode
		controller.onStatusChange = onStatusChange
		return controller
	}

	func updateUIViewController(_ controller: QRScannerViewController, context: Context) {
		controller.onCode = onCode
		controller.onStatusChange = onStatusChange
	}

	static func dismantleUIViewController(_ controller: QRScannerViewController, coordinator: ()) {
		controller.stop()
	}
}

final class QRScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
	var onCode: ((String) -> Void)?
	var onStatusChange: ((CameraStatus) -> Void)?

	private let session = AVCaptureSession()
	private let previewLayer = AVCaptureVideoPreviewLayer()
	/// `startRunning`/`stopRunning` block, so they run off the main thread.
	private let sessionQueue = DispatchQueue(label: "app.qrcp.camera")
	private var foundCode = false

	override func viewDidLoad() {
		super.viewDidLoad()
		view.backgroundColor = .clear
		previewLayer.session = session
		previewLayer.videoGravity = .resizeAspectFill
		view.layer.addSublayer(previewLayer)
		Task { await start() }
	}

	override func viewDidLayoutSubviews() {
		super.viewDidLayoutSubviews()
		previewLayer.frame = view.bounds
	}

	func stop() {
		let session = session
		sessionQueue.async { session.stopRunning() }
	}

	private func start() async {
		switch AVCaptureDevice.authorizationStatus(for: .video) {
		case .authorized:
			break
		case .notDetermined:
			guard await AVCaptureDevice.requestAccess(for: .video) else {
				onStatusChange?(.denied)
				return
			}
		default:
			onStatusChange?(.denied)
			return
		}

		guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
			?? AVCaptureDevice.default(for: .video),
			let input = try? AVCaptureDeviceInput(device: camera)
		else {
			onStatusChange?(.unavailable)
			return
		}

		let output = AVCaptureMetadataOutput()
		session.beginConfiguration()
		guard session.canAddInput(input), session.canAddOutput(output) else {
			session.commitConfiguration()
			onStatusChange?(.unavailable)
			return
		}
		session.addInput(input)
		session.addOutput(output)
		output.setMetadataObjectsDelegate(self, queue: .main)
		output.metadataObjectTypes = [.qr]
		session.commitConfiguration()

		let session = session
		await withCheckedContinuation { continuation in
			sessionQueue.async {
				session.startRunning()
				continuation.resume()
			}
		}
		onStatusChange?(.running)
	}

	nonisolated func metadataOutput(
		_ output: AVCaptureMetadataOutput,
		didOutput metadataObjects: [AVMetadataObject],
		from connection: AVCaptureConnection,
	) {
		let codes = metadataObjects.compactMap { ($0 as? AVMetadataMachineReadableCodeObject)?.stringValue }
		guard let code = codes.first else { return }
		// The delegate queue is `.main` (see `start()`).
		MainActor.assumeIsolated { found(code) }
	}

	private func found(_ code: String) {
		guard !foundCode else { return }
		foundCode = true
		stop()
		onCode?(code)
	}
}
