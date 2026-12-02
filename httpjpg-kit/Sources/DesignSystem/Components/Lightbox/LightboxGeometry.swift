import CoreGraphics

enum LightboxGeometry {
    static let maximumZoom: CGFloat = 4

    static let minimumDoubleTapZoom: CGFloat = 2

    static func fittedSize(aspectRatio: CGFloat, in bounds: CGSize) -> CGSize {
        guard aspectRatio > 0, bounds.width > 0, bounds.height > 0 else { return bounds }
        if bounds.width / bounds.height > aspectRatio {
            return CGSize(width: bounds.height * aspectRatio, height: bounds.height)
        }
        return CGSize(width: bounds.width, height: bounds.width / aspectRatio)
    }

    static func fittedRect(aspectRatio: CGFloat, in rect: CGRect) -> CGRect {
        let size = fittedSize(aspectRatio: aspectRatio, in: rect.size)
        return CGRect(
            x: rect.midX - size.width / 2,
            y: rect.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
    }

    static func sourceImageRect(_ frame: CGRect, aspectRatio: CGFloat, fills: Bool) -> CGRect {
        fills ? frame : fittedRect(aspectRatio: aspectRatio, in: frame)
    }

    static func doubleTapZoom(fitted: CGSize, in bounds: CGSize, maximum: CGFloat) -> CGFloat {
        guard fitted.width > 0, fitted.height > 0 else { return 1 }
        let filling = max(bounds.width / fitted.width, bounds.height / fitted.height)
        return min(max(filling, minimumDoubleTapZoom), maximum)
    }

    static func isVisible(_ rect: CGRect, in bounds: CGRect) -> Bool {
        rect.width > 0 && rect.height > 0 && rect.intersects(bounds)
    }
}
