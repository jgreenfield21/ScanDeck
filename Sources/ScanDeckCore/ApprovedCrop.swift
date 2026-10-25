import Foundation

/// The exact crop geometry approved during review and later used for export.
///
/// Keeping this value in the durable batch session makes a green review verdict
/// a promise about the output: publication consumes this recipe instead of
/// running media detection a second time and potentially reaching a different
/// answer.
public struct PixelRect: Codable, Equatable, Hashable, Sendable {
    public let x: Int
    public let y: Int
    public let width: Int
    public let height: Int

    public init(x: Int, y: Int, width: Int, height: Int) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public var maxX: Int { x + width }
    public var maxY: Int { y + height }

    public func intersection(width sourceWidth: Int, height sourceHeight: Int) -> PixelRect {
        let minimumX = max(0, x)
        let minimumY = max(0, y)
        let maximumX = min(sourceWidth, maxX)
        let maximumY = min(sourceHeight, maxY)
        return PixelRect(
            x: minimumX,
            y: minimumY,
            width: max(0, maximumX - minimumX),
            height: max(0, maximumY - minimumY)
        )
    }
}

public struct CropAnalysis: Codable, Equatable, Sendable {
    public struct Deskew: Codable, Equatable, Sendable {
        public let angleDegrees: Double
        public let centreX: Double
        public let centreY: Double
        public let mediaWidth: Double
        public let mediaHeight: Double

        public init(
            angleDegrees: Double,
            centreX: Double,
            centreY: Double,
            mediaWidth: Double,
            mediaHeight: Double
        ) {
            self.angleDegrees = angleDegrees
            self.centreX = centreX
            self.centreY = centreY
            self.mediaWidth = mediaWidth
            self.mediaHeight = mediaHeight
        }
    }

    public let sourceWidth: Int
    public let sourceHeight: Int
    public let dpi: Int
    public let mediaBounds: PixelRect
    public let requestedCropBounds: PixelRect
    public let availableCropBounds: PixelRect
    public let requestedInsets: PixelInsets
    public let insufficientEdges: Set<ScanEdge>
    public let threshold: UInt8
    public let confidence: Double
    public let deskew: Deskew?
    public let outputWidth: Int
    public let outputHeight: Int

    public init(
        sourceWidth: Int,
        sourceHeight: Int,
        dpi: Int,
        mediaBounds: PixelRect,
        requestedCropBounds: PixelRect,
        availableCropBounds: PixelRect,
        requestedInsets: PixelInsets,
        insufficientEdges: Set<ScanEdge>,
        threshold: UInt8,
        confidence: Double,
        deskew: Deskew?,
        outputWidth: Int,
        outputHeight: Int
    ) {
        self.sourceWidth = sourceWidth
        self.sourceHeight = sourceHeight
        self.dpi = dpi
        self.mediaBounds = mediaBounds
        self.requestedCropBounds = requestedCropBounds
        self.availableCropBounds = availableCropBounds
        self.requestedInsets = requestedInsets
        self.insufficientEdges = insufficientEdges
        self.threshold = threshold
        self.confidence = confidence
        self.deskew = deskew
        self.outputWidth = outputWidth
        self.outputHeight = outputHeight
    }

    public var tiltDegrees: Double? { deskew?.angleDegrees }

    public var isPublishable: Bool {
        insufficientEdges.isEmpty && requestedCropBounds == availableCropBounds
    }
}
