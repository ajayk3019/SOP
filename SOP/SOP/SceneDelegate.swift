//
//  SceneDelegate.swift
//  SOP
//
//  Apps built with the iOS 27 SDK must use the UIScene life cycle, so the
//  window and the launch routing that used to live in AppDelegate are here.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // UIKit has already created `window` and loaded Main.storyboard's initial
        // screen (UISceneStoryboardFile in Info.plist). If a user is still logged in,
        // swap that for their dashboard.
        window?.overrideUserInterfaceStyle = .light
        showDashboardForSavedUser()
    }

    private func showDashboardForSavedUser() {
        guard UserDefaults.standard.object(forKey: "kUserId") != nil else { return }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let getStage = UserDefaults.standard.string(forKey: "kUserStage") ?? ""

        if getStage == "1" {
            let homeVC = storyboard.instantiateViewController(withIdentifier: "SelectStage1Option") as! SelectStage1Option
            showWithHiddenNavigationBar(homeVC)
        } else if getStage == "22" {
            let homeVC = storyboard.instantiateViewController(withIdentifier: "Stage22DashBoardVC") as! Stage22DashBoardVC
            showWithHiddenNavigationBar(homeVC)
        } else if getStage == "storeuser" {
            let homeVC = storyboard.instantiateViewController(withIdentifier: "StoreDashBoardVC") as! StoreDashBoardVC
            showWithHiddenNavigationBar(homeVC)
        } else {
            let homeVC = storyboard.instantiateViewController(withIdentifier: "HomeViewController") as! HomeViewController
            let homeScreenNavigationVC = UINavigationController()
            homeScreenNavigationVC.viewControllers = [homeVC]
            homeScreenNavigationVC.navigationBar.prefersLargeTitles = true
            homeScreenNavigationVC.navigationBar.largeTitleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.white]
            homeScreenNavigationVC.navigationBar.barTintColor = #colorLiteral(red: 0.222776711, green: 0.5253188014, blue: 0.6992447376, alpha: 1)
            homeScreenNavigationVC.navigationBar.backgroundColor = #colorLiteral(red: 0.222776711, green: 0.5253188014, blue: 0.6992447376, alpha: 1)
            window?.rootViewController = homeScreenNavigationVC
            window?.makeKeyAndVisible()
        }
    }

    /// Back to the "till stage 21 / stage 22" login choice. Called on logout.
    func showLoginTypeScreen() {
        let routeVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "SelectLoginTypeVC") as! SelectLoginTypeVC
        let navigationController = UINavigationController(rootViewController: routeVC)
        navigationController.navigationBar.isHidden = true
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }

    private func showWithHiddenNavigationBar(_ viewController: UIViewController) {
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.setNavigationBarHidden(true, animated: false)
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
}
