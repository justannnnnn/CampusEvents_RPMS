//
//  RatingRepository.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 28.12.2026.
//

import CoreData

final class RatingRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataManager.shared.context) {
        self.context = context
    }

    // MARK: - Create or Update

    func save(
        user: UserEntity,
        activity: ActivityEntity,
        score: Int16,
        comment: String?
    ) throws {

        guard (1...5).contains(score) else {
            throw RepositoryError.saveFailed(
                NSError(
                    domain: "RatingRepository",
                    code: 1,
                    userInfo: [
                        NSLocalizedDescriptionKey: "Оценка должна быть от 1 до 5"
                    ]
                )
            )
        }

        let request = NSFetchRequest<RatingEntity>(entityName: "Rating")
        request.predicate = NSPredicate(
            format: "user == %@ AND activity == %@",
            user,
            activity
        )
        request.fetchLimit = 1

        let rating = try context.fetch(request).first
            ?? RatingEntity(context: context)

        rating.id = rating.id ?? UUID()
        rating.user = user
        rating.activity = activity
        rating.score = score
        rating.comment = comment
        rating.createdAt = Date()

        try context.save()
    }

    // MARK: - Read

    func fetch(user: UserEntity, activity: ActivityEntity) throws -> RatingEntity? {
        let request = NSFetchRequest<RatingEntity>(entityName: "Rating")

        request.predicate = NSPredicate(
            format: "user == %@ AND activity == %@",
            user,
            activity
        )

        request.fetchLimit = 1

        return try context.fetch(request).first
    }

    func fetchAll(for activity: ActivityEntity) throws -> [RatingEntity] {
        let request = NSFetchRequest<RatingEntity>(entityName: "Rating")

        request.predicate = NSPredicate(
            format: "activity == %@",
            activity
        )

        request.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]

        return try context.fetch(request)
    }
}
