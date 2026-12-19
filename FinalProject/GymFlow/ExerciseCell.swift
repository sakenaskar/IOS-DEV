import UIKit

final class ExerciseCell: UITableViewCell {
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var infoLabel: UILabel!
    @IBOutlet private weak var photo: UIImageView!
    private let preview = ExercisePreviewLoader()

    func configure(name: String, info: String, url: URL? = nil, video: URL? = nil) {
        nameLabel.text = name
        infoLabel.text = info
        photo.layer.cornerRadius = 10
        photo.clipsToBounds = true
        preview.load(into: photo, video: video, image: url)

    }

    override func prepareForReuse() {
        super.prepareForReuse()
        preview.cancel()
        photo.image = nil
        nameLabel.text = nil
        infoLabel.text = nil
    }
}
