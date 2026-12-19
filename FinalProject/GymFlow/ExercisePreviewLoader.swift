import UIKit
import AVFoundation
import Kingfisher

// Reused by the catalog and the details screen.
@MainActor
final class ExercisePreviewLoader {
    private static let frames: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.countLimit = 80
        cache.totalCostLimit = 40 * 1024 * 1024
        return cache
    }()
    private weak var imageView: UIImageView?
    private var task: Task<Void, Never>?
    private var generator: AVAssetImageGenerator?
    private var imageTask: DownloadTask?
    private var requestID = UUID()

    func load(into imageView: UIImageView, video: URL?, image: URL?, large: Bool = false) {
        cancel()
        self.imageView = imageView
        let id = requestID
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = UIColor(white: 0.12, alpha: 1)
        imageView.image = UIImage(systemName: video == nil ? "photo" : "play.rectangle")
        // The API image is displayed while the real video frame is being prepared.
        if let image = image {
            imageTask = KingfisherManager.shared.retrieveImage(with: image) { [weak self] result in
                DispatchQueue.main.async {
                    guard let self = self, self.requestID == id else { return }
                    if case .success(let value) = result {
                        self.imageView?.image = value.image
                        self.imageView?.backgroundColor = UIColor(white: 0.92, alpha: 1)
                    }
                }
            }
        }
        guard let video = video else { return }
        if let cached = Self.frames.object(forKey: video as NSURL) {
            show(cached, large: large)
            return
        }
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: video))
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 720, height: 720)
        self.generator = generator
        task = Task { [weak self] in
            do {
                let result = try await generator.image(at: CMTime(seconds: 0.5, preferredTimescale: 600))
                guard !Task.isCancelled, let self = self, self.requestID == id else { return }
                let frame = UIImage(cgImage: result.image)
                Self.frames.setObject(frame, forKey: video as NSURL, cost: result.image.bytesPerRow * result.image.height)
                self.show(frame, large: large)
            } catch {
                // Keep the genuine API illustration if a video frame cannot be read.
            }
        }
    }

    private func show(_ frame: UIImage, large: Bool) {
        requestID = UUID()
        imageTask?.cancel()
        // A portrait video stays fully visible in the detail screen.
        imageView?.contentMode = large ? .scaleAspectFit : .scaleAspectFill
        imageView?.backgroundColor = .black
        imageView?.image = frame
    }

    func cancel() {
        requestID = UUID()
        task?.cancel()
        generator?.cancelAllCGImageGeneration()
        imageTask?.cancel()
        imageTask = nil
        task = nil
        generator = nil
    }
}
