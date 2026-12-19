import UIKit

final class HomeViewController: UIViewController {
    @IBOutlet private weak var summaryLabel: UILabel!

    // MARK: - Setup
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        summaryLabel.text = workoutSummary(WorkoutStorage.shared.load())
    }

    // MARK: - Navigation
    @IBAction private func muscleTapped(_ sender: UIButton) {
        guard let name = sender.title(for: .normal),
              let navigation = tabBarController?.viewControllers?[1] as? UINavigationController,
              let catalog = navigation.viewControllers.first as? ExercisesViewController else { return }
        navigation.popToRootViewController(animated: false)
        catalog.selectCategory(name)
        tabBarController?.selectedIndex = 1
    }

    @IBAction private func browseTapped(_ sender: UIButton) { tabBarController?.selectedIndex = 1 }
    @IBAction private func workoutTapped(_ sender: UIButton) { tabBarController?.selectedIndex = 2 }
}
