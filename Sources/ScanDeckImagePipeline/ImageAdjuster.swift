import CoreGraphics
import CoreImage
import Foundation
import ScanDeckCore

public enum ImageAdjuster {
    public static func apply(
        _ adjustments: PostProcessingAdjustments,
        to image: CGImage
    ) throws -> CGImage {
        guard !adjustments.isNeutral else { return image }

        let input = CIImage(cgImage: image)
        let output = input.applyingFilter(
            "CIColorControls",
            parameters: [
                kCIInputBrightnessKey: Double(adjustments.brightness) / 100,
                kCIInputContrastKey: 1 + Double(adjustments.contrast) / 100,
                kCIInputSaturationKey: 1,
            ]
        )
        let context = CIContext(options: [.cacheIntermediates: false])
        guard let result = context.createCGImage(output, from: input.extent) else {
            throw ImageAdjustmentError.cannotRender
        }
        return result
    }
}

public enum ImageAdjustmentError: Error, LocalizedError, Sendable {
    case cannotRender

    public var errorDescription: String? {
        "The brightness and contrast adjustment could not be rendered."
    }
}
