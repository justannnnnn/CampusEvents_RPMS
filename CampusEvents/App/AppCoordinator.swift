//
//  AppCoordinator.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import UIKit

final class AppCoordinator {

    private let window: UIWindow?
    private let userRepository = UserRepository()

    init(window: UIWindow?) {
        self.window = window
    }

    func start() {
        let email = UserDefaults.standard.string(
            forKey: "currentUserEmail"
        )

        if let email = email,
           let users = try? userRepository.fetchAll(),
           users.contains(where: { $0.email?.lowercased() == email.lowercased() }) {
            showMainScreen()
        } else {
            showRegistration()
        }
    }

    private func showRegistration() {
        let registration = RegistrationViewController()

        registration.onRegistered = { [weak self] in
            self?.showMainScreen()
        }

        let navigationController = UINavigationController(
            rootViewController: registration
        )

        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }

    private func showMainScreen() {
        let tabBarController = UITabBarController()

        let timeline = TimelineViewController()
        timeline.tabBarItem = UITabBarItem(
            title: "Мероприятия",
            image: UIImage(systemName: "calendar"),
            selectedImage: UIImage(systemName: "calendar.fill")
        )

        let history = HistoryViewController()
        history.tabBarItem = UITabBarItem(
            title: "Мои записи",
            image: UIImage(systemName: "clock"),
            selectedImage: UIImage(systemName: "clock.fill")
        )

        let create = CreateActivityViewController()
        create.tabBarItem = UITabBarItem(
            title: "Создать",
            image: UIImage(systemName: "plus.circle"),
            selectedImage: UIImage(systemName: "plus.circle.fill")
        )

        let profile = ProfileViewController()
        profile.tabBarItem = UITabBarItem(
            title: "Профиль",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )

        tabBarController.viewControllers = [
            UINavigationController(rootViewController: timeline),
            UINavigationController(rootViewController: history),
            UINavigationController(rootViewController: create),
            UINavigationController(rootViewController: profile)
        ]

        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
    }
}
