import UIKit

final class WorkoutViewController: UIViewController {
    @IBOutlet private weak var summaryLabel: UILabel!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    private let api = APIService()
    private var pendingMedia = Set<Int>()
    private var items: [WorkoutExercise] = []

    // MARK: - Setup
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 88
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
        restoreMissingMedia()
    }

    private func reload() {
        items = WorkoutStorage.shared.load()
        summaryLabel.text = workoutSummary(items)
        emptyLabel.isHidden = !items.isEmpty
        tableView.reloadData()
    }

    // Older versions saved only the ID and workout numbers.
    private func restoreMissingMedia() {
        for item in items where item.imageURL == nil && item.videoURL == nil {
            let id = item.exerciseID
            guard pendingMedia.insert(id).inserted else { continue }
            api.loadExercise(id: id) { [weak self] result in
                guard let self = self else { return }
                self.pendingMedia.remove(id)
                if case .success(let exercise) = result {
                    WorkoutStorage.shared.updateMedia(for: exercise)
                    self.reload()
                }
            }
        }
    }

    @IBAction private func browseTapped(_ sender: UIButton) { tabBarController?.selectedIndex = 1 }
}

// MARK: - Table view
extension WorkoutViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ExerciseCell", for: indexPath) as? ExerciseCell else { return UITableViewCell() }
        let item = items[indexPath.row]
        cell.configure(name: item.name, info: item.summary + (item.included ? "" : " · Paused"), url: item.imageURL, video: item.videoURL)
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let editor = storyboard?.instantiateViewController(withIdentifier: "Editor") as? AddExerciseViewController else { return }
        editor.item = items[indexPath.row]
        editor.isEditingItem = true
        editor.delegate = self
        present(editor, animated: true)
    }
}

// MARK: - Editor delegate
extension WorkoutViewController: WorkoutEditorDelegate {
    func editorDidSave(_ item: WorkoutExercise) {
        WorkoutStorage.shared.add(item)
        reload()
    }
    func editorDidRemove(id: Int) {
        WorkoutStorage.shared.remove(id: id)
        reload()
    }
}
