import UIKit

protocol WorkoutEditorDelegate: AnyObject {
    func editorDidSave(_ item: WorkoutExercise)
    func editorDidRemove(id: Int)
}

final class AddExerciseViewController: UIViewController {
    var item: WorkoutExercise?
    var isEditingItem = false
    weak var delegate: WorkoutEditorDelegate?
    @IBOutlet private weak var heading: UILabel!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var setsField: UITextField!
    @IBOutlet private weak var repsField: UITextField!
    @IBOutlet private weak var weightField: UITextField!
    @IBOutlet private weak var includedSwitch: UISwitch!
    @IBOutlet private weak var saveButton: UIButton!
    @IBOutlet private weak var removeButton: UIButton!

    // MARK: - Setup
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let item = item else { return }
        heading.text = isEditingItem ? "Edit exercise" : "Add exercise"
        nameLabel.text = item.name
        setsField.text = String(item.sets)
        repsField.text = String(item.reps)
        weightField.text = String(item.weight)
        includedSwitch.isOn = item.included
        removeButton.isHidden = !isEditingItem
        saveButton.setTitle(isEditingItem ? "Update exercise" : "Save exercise", for: .normal)
    }

    // MARK: - Actions
    @IBAction private func saveTapped(_ sender: UIButton) {
        guard var item = item,
              let sets = Int(setsField.text ?? ""), (1...99).contains(sets),
              let reps = Int(repsField.text ?? ""), (1...999).contains(reps),
              let weight = Double((weightField.text ?? "").replacingOccurrences(of: ",", with: ".")), weight.isFinite, (0...2000).contains(weight) else {
            let alert = UIAlertController(title: "Check your numbers", message: "Enter valid sets, reps and weight (0 or more).", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        item.sets = sets
        item.reps = reps
        item.weight = weight
        item.included = includedSwitch.isOn
        delegate?.editorDidSave(item)
        dismiss(animated: true)
    }

    @IBAction private func cancelTapped(_ sender: UIButton) { dismiss(animated: true) }
    @IBAction private func removeTapped(_ sender: UIButton) {
        guard let item = item else { return }
        delegate?.editorDidRemove(id: item.exerciseID)
        dismiss(animated: true)
    }
}
