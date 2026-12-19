import UIKit

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let icons = ["house", "dumbbell", "list.clipboard"]
        for (index, controller) in (viewControllers ?? []).enumerated() where icons.indices.contains(index) {
            controller.tabBarItem.image = UIImage(systemName: icons[index])
        }
        tabBar.tintColor = UIColor(red: 197/255, green: 248/255, blue: 74/255, alpha: 1)
    }
}
