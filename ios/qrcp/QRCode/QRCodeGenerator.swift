import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

enum QRCodeGenerator {
	/// A crisp, one-pixel-per-module QR code (ink on white), or `nil` when the text is too long to fit in one code.
	/// Display it with `.interpolation(.none)` so it scales up without blurring.
	static func image(for text: String) -> UIImage? {
		let generator = CIFilter.qrCodeGenerator()
		generator.message = Data(text.utf8)
		generator.correctionLevel = "L"
		guard let code = generator.outputImage else { return nil }

		let colored = CIFilter.falseColor()
		colored.inputImage = code
		colored.color0 = CIColor(red: 0x12 / 255, green: 0x12 / 255, blue: 0x12 / 255)
		colored.color1 = CIColor(red: 1, green: 1, blue: 1)
		guard let output = colored.outputImage,
			let cgImage = CIContext().createCGImage(output, from: output.extent)
		else { return nil }
		return UIImage(cgImage: cgImage)
	}
}

enum QRCodeReader {
	/// The text of the first QR code found in an image file (a screenshot or photo), if any.
	nonisolated static func firstCode(inImageData data: Data) -> String? {
		guard let image = CIImage(data: data, options: [.applyOrientationProperty: true]),
			let detector = CIDetector(
				ofType: CIDetectorTypeQRCode,
				context: nil,
				options: [CIDetectorAccuracy: CIDetectorAccuracyHigh],
			)
		else { return nil }
		return detector.features(in: image)
			.compactMap { ($0 as? CIQRCodeFeature)?.messageString }
			.first
	}
}
