import UIKit

final class ExercisesViewController: UIViewController {
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var categoryControl: UISegmentedControl!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    private let api = APIService()
    private var exercises: [Exercise] = []
    private var filtered: [Exercise] = []
    private enum State { case loading, ready, error }
    private var state = State.loading
    private var equipmentFilter: String?

    // MARK: - Setup
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        searchBar.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 88
        searchBar.searchBarStyle = .minimal
        categoryControl.selectedSegmentTintColor = UIColor(red: 197/255, green: 248/255, blue: 74/255, alpha: 1)
        categoryControl.setTitleTextAttributes([.foregroundColor: UIColor.black], for: .selected)
        fetch()
    }

    private func fetch() {
        state = .loading
        updateState()
        api.loadExercises { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let items):
                self.exercises = items
                self.state = .ready
                self.applyFilters()
            case .failure:
                self.state = .error
                self.updateState()
            }
        }
    }

    private func updateState() {
        if state == .loading { spinner.startAnimating() } else { spinner.stopAnimating() }
        spinner.isHidden = state != .loading
        retryButton.isHidden = state != .error
        tableView.alpha = state == .ready ? 1 : 0
        tableView.isUserInteractionEnabled = state == .ready
        statusLabel.isHidden = state == .ready && !filtered.isEmpty
        switch state {
        case .loading: statusLabel.text = "Loading video exercises…"
        case .error: statusLabel.text = "Could not load exercises. Check your internet connection."
        case .ready: statusLabel.text = "No video exercises found. Try another filter."
        }
    }

    // MARK: - Search and filters
    func selectCategory(_ name: String) {
        loadViewIfNeeded()
        for index in 0..<categoryControl.numberOfSegments where categoryControl.titleForSegment(at: index) == name {
            categoryControl.selectedSegmentIndex = index
            searchBar.text = ""
            equipmentFilter = nil
            applyFilters()
            break
        }
    }

    private func applyFilters() {
        let text = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let category = categoryControl.titleForSegment(at: categoryControl.selectedSegmentIndex) ?? "All"
        filtered = exercises.filter { exercise in
            let matchesCategory = category == "All" || exercise.group.localizedCaseInsensitiveContains(category)
            let matchesText = text.isEmpty || exercise.name.localizedCaseInsensitiveContains(text) || exercise.group.localizedCaseInsensitiveContains(text)
            let matchesGear = equipmentFilter.map { exercise.gear.localizedCaseInsensitiveContains($0) } ?? true
            return matchesCategory && matchesText && matchesGear
        }
        tableView.reloadData()
        updateState()
    }

    @IBAction private func categoryChanged(_ sender: UISegmentedControl) { applyFilters() }
    @IBAction private func retryTapped(_ sender: UIButton) { fetch() }
    @IBAction private func filterTapped(_ sender: UIButton) {
        guard let filter = storyboard?.instantiateViewController(withIdentifier: "Filters") as? FiltersViewController else { return }
        filter.current = equipmentFilter
        filter.onApply = { [weak self] value in
            self?.equipmentFilter = value
            self?.applyFilters()
        }
        present(filter, animated: true)
    }
}

// MARK: - Search bar delegate
extension ExercisesViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) { applyFilters() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
}

// MARK: - Table view
extension ExercisesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { filtered.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ExerciseCell", for: indexPath) as? ExerciseCell else { return UITableViewCell() }
        let item = filtered[indexPath.row]
        let info = item.group + (item.gear.isEmpty ? "" : " · " + item.gear)
        cell.configure(name: item.name, info: info + (item.videoURL == nil ? "" : " · ▶ Video"), url: item.imageURL, video: item.videoURL)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let detail = storyboard?.instantiateViewController(withIdentifier: "Detail") as? ExerciseDetailViewController else { return }
        detail.exercise = filtered[indexPath.row]
        navigationController?.pushViewController(detail, animated: true)
    }
}
