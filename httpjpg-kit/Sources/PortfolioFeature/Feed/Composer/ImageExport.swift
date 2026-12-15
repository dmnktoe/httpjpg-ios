import CoreGraphics
import Foundation
import ImageIO
import UIKit

enum ImageExport {
    enum Kind: Equatable {
        case jpeg, png, gif, webp, other

        var fileExtension: String? {
            switch self {
            case .jpeg: return "jpg"
            case .png: return "png"
            case .gif: return "gif"
            case .webp: return "webp"
            case .other: return nil
            }
        }

        var contentType: String? {
            switch self {
            case .jpeg: return "image/jpeg"
            case .png: return "image/png"
            case .gif: return "image/gif"
            case .webp: return "image/webp"
            case .other: return nil
            }
        }
    }

    struct File {
        let data: Data
        let pixelSize: CGSize
        let fileExtension: String
        let contentType: String
    }

    static let maxPixelLength = 2560
    static let jpegQuality: CGFloat = 0.9

    static func kind(of data: Data) -> Kind {
        let bytes = [UInt8](data.prefix(12))
        if bytes.starts(with: [0xFF, 0xD8, 0xFF]) { return .jpeg }
        if bytes.starts(with: [0x89, 0x50, 0x4E, 0x47]) { return .png }
        if bytes.starts(with: [0x47, 0x49, 0x46, 0x38]) { return .gif }
        if bytes.count == 12,
           bytes[0 ..< 4] == [0x52, 0x49, 0x46, 0x46],
           bytes[8 ..< 12] == [0x57, 0x45, 0x42, 0x50] {
            return .webp
        }
        return .other
    }

    static func displayPixelSize(of data: Data) -> CGSize? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.doubleValue,
              let height = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.doubleValue,
              width > 0, height > 0
        else { return nil }
        let orientation = (properties[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1
        return orientation >= 5 ? CGSize(width: height, height: width) : CGSize(width: width, height: height)
    }

    static func preview(from data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelLength,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: image, scale: 1, orientation: .up)
    }

    static func cropped(_ preview: UIImage, to unitRect: CGRect) -> File? {
        guard let source = preview.cgImage else { return nil }
        let imageSize = CGSize(width: source.width, height: source.height)
        let rect = CropGeometry.pixelRect(unitRect: unitRect, imageSize: imageSize)
        guard let cut = source.cropping(to: rect) else { return nil }
        return jpeg(UIImage(cgImage: cut, scale: 1, orientation: .up))
    }

    static func whole(original: Data, preview: UIImage) -> File? {
        let fileKind = Self.kind(of: original)
        // Storyblok's WebP renditions keep the raw pixels and browsers ignore the orientation tag in WebP, so only an upright file goes up as it is.
        if isUpright(original),
           let fileExtension = fileKind.fileExtension,
           let contentType = fileKind.contentType,
           let pixelSize = displayPixelSize(of: original),
           let data = withoutLocation(original) {
            return File(
                data: data,
                pixelSize: pixelSize,
                fileExtension: fileExtension,
                contentType: contentType
            )
        }
        return jpeg(preview)
    }

    static func isUpright(_ data: Data) -> Bool {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        else { return true }
        return ((properties[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1) == 1
    }

    static func hasLocation(_ data: Data) -> Bool {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        else { return false }
        return properties[kCGImagePropertyGPSDictionary] != nil
    }

    static func withoutLocation(_ data: Data) -> Data? {
        guard hasLocation(data) else { return data }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(source)
        else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            output as CFMutableData,
            type,
            CGImageSourceGetCount(source),
            nil
        ) else { return nil }
        let options: [CFString: Any] = [kCGImageMetadataShouldExcludeGPS: true]
        guard CGImageDestinationCopyImageSource(destination, source, options as CFDictionary, nil) else {
            return nil
        }
        let stripped = output as Data
        return hasLocation(stripped) ? nil : stripped
    }

    static func jpeg(_ image: UIImage) -> File? {
        guard let cgImage = image.cgImage,
              let data = image.jpegData(compressionQuality: jpegQuality)
        else { return nil }
        return File(
            data: data,
            pixelSize: CGSize(width: cgImage.width, height: cgImage.height),
            fileExtension: "jpg",
            contentType: "image/jpeg"
        )
    }
}
