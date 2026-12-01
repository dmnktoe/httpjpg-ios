import SwiftUI
import Tokens
import UIKit

final class LightboxPage: UIView, UIScrollViewDelegate {
    var onSingleTap: (() -> Void)?

    private let item: LightboxItem
    private let scrollView = UIScrollView()
    private let imageView = UIImageView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private var failureView: UIView?
    private var loadTask: Task<Void, Never>?
    private var laidOutSize = CGSize.zero

    init(item: LightboxItem) {
        self.item = item
        super.init(frame: .zero)
        backgroundColor = .clear

        scrollView.delegate = self
        scrollView.minimumZoomScale = 1
        scrollView.maximumZoomScale = LightboxGeometry.maximumZoom
        scrollView.bouncesZoom = true
        // Without bounce a picture at rest cannot scroll, so its pan leaves vertical drags to the dismissal.
        scrollView.alwaysBounceHorizontal = false
        scrollView.alwaysBounceVertical = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.decelerationRate = .fast
        scrollView.backgroundColor = .clear
        addSubview(scrollView)

        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        scrollView.addSubview(imageView)

        spinner.color = UIColor(Palette.white)
        spinner.hidesWhenStopped = true
        addSubview(spinner)

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)

        let singleTap = UITapGestureRecognizer(target: self, action: #selector(handleSingleTap))
        singleTap.require(toFail: doubleTap)
        scrollView.addGestureRecognizer(singleTap)

        imageView.image = LightboxImageLoader.cachedImage(at: item.placeholderURL)
        load()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var panGestureRecognizer: UIPanGestureRecognizer {
        scrollView.panGestureRecognizer
    }

    var displayedImage: UIImage? {
        imageView.image
    }

    var isZoomed: Bool {
        scrollView.zoomScale > scrollView.minimumZoomScale + Self.zoomTolerance
    }

    var imageAspectRatio: CGFloat? {
        guard let size = imageView.image?.size, size.width > 0, size.height > 0 else { return nil }
        return size.width / size.height
    }

    func imageFrame(in view: UIView) -> CGRect {
        imageView.convert(imageView.bounds, to: view)
    }

    func resetZoom() {
        guard isZoomed else { return }
        scrollView.setZoomScale(scrollView.minimumZoomScale, animated: false)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.frame = bounds
        spinner.center = CGPoint(x: bounds.midX, y: bounds.midY)
        failureView?.frame = bounds
        guard bounds.width > 0, bounds.height > 0, bounds.size != laidOutSize else { return }
        laidOutSize = bounds.size
        fitImage()
    }

    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        if newSuperview == nil {
            loadTask?.cancel()
        }
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerImage()
    }

    private func load() {
        guard let url = item.url else {
            if imageView.image == nil {
                showFailure()
            }
            return
        }
        if imageView.image == nil {
            spinner.startAnimating()
        }
        let isAnimated = item.isAnimated
        loadTask = Task { [weak self] in
            let image = await LightboxImageLoader.image(at: url, animated: isAnimated)
            guard !Task.isCancelled, let self else { return }
            self.spinner.stopAnimating()
            if let image {
                self.show(image)
            } else if self.imageView.image == nil {
                self.showFailure()
            }
        }
    }

    private func show(_ image: UIImage) {
        let previous = imageAspectRatio
        imageView.image = image
        guard let aspect = imageAspectRatio else { return }
        if let previous, abs(previous - aspect) < Self.aspectTolerance {
            return
        }
        laidOutSize = .zero
        setNeedsLayout()
    }

    private func fitImage() {
        scrollView.zoomScale = scrollView.minimumZoomScale
        let aspect = imageAspectRatio ?? item.aspectRatio ?? bounds.width / bounds.height
        let size = LightboxGeometry.fittedSize(aspectRatio: aspect, in: bounds.size)
        imageView.frame = CGRect(origin: .zero, size: size)
        scrollView.contentSize = size
        centerImage()
    }

    private func centerImage() {
        let content = scrollView.contentSize
        let visible = scrollView.bounds.size
        imageView.center = CGPoint(
            x: max(visible.width, content.width) / 2,
            y: max(visible.height, content.height) / 2
        )
    }

    private func showFailure() {
        guard failureView == nil else { return }
        let failure = UIHostingConfiguration {
            AsciiArt(Ascii.offline, label: "Image unavailable", size: Typography.Size.xxs, opacity: Opacities.muted)
                .foregroundStyle(Palette.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .margins(.all, 0)
        .makeContentView()
        failure.backgroundColor = .clear
        failure.frame = bounds
        addSubview(failure)
        failureView = failure
    }

    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        guard imageView.image != nil else { return }
        if isZoomed {
            scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
            return
        }
        let zoom = LightboxGeometry.doubleTapZoom(
            fitted: imageView.bounds.size,
            in: scrollView.bounds.size,
            maximum: scrollView.maximumZoomScale
        )
        let point = gesture.location(in: imageView)
        let size = CGSize(width: scrollView.bounds.width / zoom, height: scrollView.bounds.height / zoom)
        scrollView.zoom(
            to: CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2, width: size.width, height: size.height),
            animated: true
        )
    }

    @objc private func handleSingleTap() {
        onSingleTap?()
    }

    private static let zoomTolerance: CGFloat = 0.01

    private static let aspectTolerance: CGFloat = 0.01
}
