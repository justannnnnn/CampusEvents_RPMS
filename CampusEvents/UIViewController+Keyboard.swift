//
//  UIViewController+Keyboard.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 28.12.2026.
//

import UIKit

extension UIViewController {

    func setupKeyboardDismissOnTap() {
        let tapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboardOnTap)
        )

        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    @objc private func dismissKeyboardOnTap() {
        view.endEditing(true)
    }
}
