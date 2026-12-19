import UIKit

final class FiltersViewController: UIViewController {
    var current: String?
    var onApply: ((String?) -> Void)?
    @IBOutlet private weak var equipmentControl: UISegmentedControl!
    private let choices: [String?] = [nil, "Barbell", "Dumbbell", "Machine"]

    // MARK: - Setup
    override func viewDidLoad() {
        super.viewDidLoad()
        equipmentControl.selectedSegmentIndex = choices.firstIndex(of: current) ?? 0
    }

    // MARK: - Actions
    @IBAction private func applyTapped(_ sender: UIButton) {
        let index = equipmentControl.selectedSegmentIndex
        onApply?(choices.indices.contains(index) ? choices[index] : nil)
        dismiss(animated: true)
    }
    @IBAction private func cancelTapped(_ sender: UIButton) { dismiss(animated: true) }
}
