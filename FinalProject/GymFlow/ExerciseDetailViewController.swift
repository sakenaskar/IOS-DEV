import UIKit
import AVKit

final class ExerciseDetailViewController: UIViewController {
    var exercise: Exercise?
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var groupLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var imageView: UIImageView!
    @IBOutlet private weak var videoButton: UIButton!
    @IBOutlet private weak var videoStatusLabel: UILabel!
    @IBOutlet private weak var addButton: UIButton!
    @IBOutlet private weak var creditLabel: UILabel!
    private let preview = ExercisePreviewLoader()
    private var openingVideo = false

    // MARK: - Setup
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let exercise = exercise else { return }
        nameLabel.text = exercise.name
        groupLabel.text = "\(exercise.group) · \(exercise.gear.isEmpty ? "No equipment listed" : exercise.gear)"
        let html = exercise.english?.description ?? ""
        if let data = html.data(using: .utf8), let parsed = try? NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue], documentAttributes: nil) {
            descriptionLabel.text = parsed.string.trimmingCharacters(in: .whitespacesAndNewlines)
        } else { descriptionLabel.text = html }
        if descriptionLabel.text?.isEmpty != false { descriptionLabel.text = "No instructions available for this exercise." }
        preview.load(into: imageView, video: exercise.videoURL, image: exercise.imageURL, large: true)
        videoButton.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
        videoButton.tintColor = UIColor(red: 197/255, green: 248/255, blue: 74/255, alpha: 1)
        videoButton.setTitle("  Watch tutorial", for: .normal)
        videoButton.isEnabled = exercise.videoURL != nil
        videoStatusLabel.text = "Video from wger · Full-screen player"
        imageView.isUserInteractionEnabled = true
        imageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(previewTapped)))
        imageView.isAccessibilityElement = true
        imageView.accessibilityLabel = "Exercise video preview"
        imageView.accessibilityTraits = .button
        var credits = ["Source: wger"]
        if let author = exercise.english?.licenseAuthor, !author.isEmpty { credits.append("Text: " + author) }
        if let author = exercise.mainVideo?.licenseAuthor, !author.isEmpty { credits.append("Video: " + author) }
        if let author = exercise.mainImage?.licenseAuthor, !author.isEmpty { credits.append("Image: " + author) }
        creditLabel.text = credits.joined(separator: " · ")
        if WorkoutStorage.shared.load().contains(where: { $0.exerciseID == exercise.id }) {
            addButton.setTitle("Edit saved exercise", for: .normal)
        }
    }

    // MARK: - Video
    @objc private func previewTapped() { playVideo() }

    @IBAction private func videoTapped(_ sender: UIButton) { playVideo() }

    private func playVideo() {
        guard !openingVideo, let url = exercise?.videoURL else { return }
        openingVideo = true
        videoButton.isEnabled = false
        videoStatusLabel.text = "Opening video…"
        Task { [weak self] in
            let asset = AVURLAsset(url: url)
            let playable = (try? await asset.load(.isPlayable)) ?? false
            guard let self = self else { return }
            self.openingVideo = false
            self.videoButton.isEnabled = true
            self.videoStatusLabel.text = "Video from wger · Full-screen player"
            guard self.viewIfLoaded?.window != nil else { return }
            guard playable else {
                let alert = UIAlertController(title: "Video unavailable", message: "Could not open this video. Check your connection and try again.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(alert, animated: true)
                return
            }
            let player = AVPlayerViewController()
            player.player = AVPlayer(playerItem: AVPlayerItem(asset: asset))
            player.modalPresentationStyle = .fullScreen
            self.present(player, animated: true) { player.player?.play() }
        }
    }

    // MARK: - Workout
    @IBAction private func addTapped(_ sender: UIButton) {
        guard let exercise = exercise,
              let form = storyboard?.instantiateViewController(withIdentifier: "Editor") as? AddExerciseViewController else { return }
        let existing = WorkoutStorage.shared.load().first { $0.exerciseID == exercise.id }
        var item = existing ?? WorkoutExercise(exerciseID: exercise.id, name: exercise.name, sets: 3, reps: 10, weight: 0, included: true)
        item.imageURL = exercise.imageURL ?? item.imageURL
        item.videoURL = exercise.videoURL ?? item.videoURL
        form.item = item
        form.isEditingItem = existing != nil
        form.delegate = self
        present(form, animated: true)
    }
}

// MARK: - Editor delegate
extension ExerciseDetailViewController: WorkoutEditorDelegate {
    func editorDidSave(_ item: WorkoutExercise) {
        WorkoutStorage.shared.add(item)
        addButton.setTitle("Saved to workout ✓", for: .normal)
    }
    func editorDidRemove(id: Int) {
        WorkoutStorage.shared.remove(id: id)
        addButton.setTitle("Add to workout", for: .normal)
    }
}
