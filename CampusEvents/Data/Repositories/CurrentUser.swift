//
//  CurrentUser.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 28.12.2026.
//

import Foundation

enum CurrentUser {
    static var email: String? {
        UserDefaults.standard.string(forKey: "currentUserEmail")
    }

    static func fetch() -> UserEntity? {
        guard let email = email else { return nil }

        let repository = UserRepository()

        return try? repository.fetchAll().first {
            $0.email?.lowercased() == email.lowercased()
        }
    }
}
