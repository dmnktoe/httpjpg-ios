import CoreGraphics

enum LightboxDismissal {
    static let distanceFraction: CGFloat = 0.12

    // A release adds this many seconds of its velocity, so a short flick closes too.
    static let projectionTime: CGFloat = 0.12

    static let fadeFraction: CGFloat = 0.45

    static let minimumScale: CGFloat = 0.72

    static let driftTime: CGFloat = 0.12

    static let maximumSpringVelocity: CGFloat = 8

    static func progress(translation: CGFloat, height: CGFloat) -> CGFloat {
        guard height > 0 else { return 0 }
        return min(abs(translation) / (height * fadeFraction), 1)
    }

    static func scale(progress: CGFloat) -> CGFloat {
        1 - (1 - minimumScale) * clamped(progress)
    }

    static func backdropOpacity(progress: CGFloat) -> CGFloat {
        1 - clamped(progress)
    }

    static func shouldDismiss(translation: CGFloat, velocity: CGFloat, height: CGFloat) -> Bool {
        guard height > 0 else { return false }
        let projected = translation + velocity * projectionTime
        // Flicking back towards the middle keeps the image, however far it was pulled.
        if translation != 0, projected.sign != translation.sign {
            return false
        }
        return abs(projected) > height * distanceFraction
    }

    // Scales around the point that was touched, so it stays under the finger.
    static func transform(translation: CGPoint, anchor: CGPoint, scale: CGFloat) -> CGAffineTransform {
        CGAffineTransform(
            translationX: translation.x + anchor.x * (1 - scale),
            y: translation.y + anchor.y * (1 - scale)
        )
        .scaledBy(x: scale, y: scale)
    }

    // UIKit's spring velocity is in animation distances per second, along the path.
    static func springVelocity(_ velocity: CGPoint, from start: CGPoint, to end: CGPoint) -> CGFloat {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let distance = (dx * dx + dy * dy).squareRoot()
        guard distance > 1 else { return 0 }
        let along = (velocity.x * dx + velocity.y * dy) / distance
        return min(max(along / distance, 0), maximumSpringVelocity)
    }

    private static func clamped(_ progress: CGFloat) -> CGFloat {
        min(max(progress, 0), 1)
    }
}
