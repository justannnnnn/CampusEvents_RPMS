//
//  ActivityRepository.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import CoreData

final class ActivityRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataManager.shared.context) {
        self.context = context
    }

    // MARK: - Create

    @discardableResult
    func create(
        title: String,
        details: String,
        place: String,
        date: Date,
        category: String,
        organizer: UserEntity,
        imagePath: String? = nil
    ) throws -> ActivityEntity {

        let activity = ActivityEntity(context: context)

        activity.id = UUID()
        activity.title = title
        activity.details = details
        activity.place = place
        activity.date = date
        activity.category = category
        activity.createdAt = Date()
        activity.imagePath = imagePath
        activity.organizer = organizer

        try save()

        print("CoreData: created activity \(title)")

        return activity
    }

    // MARK: - Read

    func fetchAll() throws -> [ActivityEntity] {
        let request = NSFetchRequest<ActivityEntity>(
            entityName: "Activity"
        )

        request.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: true)
        ]

        let activities = try context.fetch(request)

        print("CoreData: fetched \(activities.count) activities")

        return activities
    }

    func fetch(by id: UUID) throws -> ActivityEntity? {
        let request = NSFetchRequest<ActivityEntity>(
            entityName: "Activity"
        )

        request.predicate = NSPredicate(
            format: "id == %@",
            id as CVarArg
        )
        request.fetchLimit = 1

        let activity = try context.fetch(request).first

        print("CoreData: fetched activity by id \(id)")

        return activity
    }

    // MARK: - Update

    func update(
        _ activity: ActivityEntity,
        title: String,
        details: String,
        place: String,
        date: Date,
        category: String,
        organizer: UserEntity,
        imagePath: String?
    ) throws {

        activity.title = title
        activity.details = details
        activity.place = place
        activity.date = date
        activity.category = category
        activity.organizer = organizer
        activity.imagePath = imagePath

        try save()

        print("CoreData: updated activity \(title)")
    }

    // MARK: - Delete

    func delete(_ activity: ActivityEntity) throws {
        context.delete(activity)

        try save()

        print("CoreData: deleted activity")
    }

    // MARK: - Private

    private func save() throws {
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            throw RepositoryError.saveFailed(error)
        }
    }
}
