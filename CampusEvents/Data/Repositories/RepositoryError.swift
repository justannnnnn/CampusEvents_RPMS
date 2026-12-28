//
//  RepositoryError.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import Foundation

enum RepositoryError: LocalizedError {
    case objectNotFound
    case alreadyRegistered
    case saveFailed(Error)

    var errorDescription: String? {
        switch self {
        case .objectNotFound:
            return "Запись не найдена"
        case .alreadyRegistered:
            return "Вы уже записаны на это мероприятие"
        case .saveFailed(let error):
            return "Ошибка сохранения: \(error.localizedDescription)"
        }
    }
}
