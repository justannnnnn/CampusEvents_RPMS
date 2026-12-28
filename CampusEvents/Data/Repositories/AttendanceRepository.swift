//
//  AttendanceRepository.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import CoreData

final class AttendanceRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataManager.shared.context) {
        self.context = context
    }

    // MARK: - Create

    @discardableResult
    func create(
        user: UserEntity,
        activity: ActivityEntity
    ) throws -> AttendanceEntity {

        // Проверяем, не записан ли пользователь уже на это мероприятие
        if try fetch(user: user, activity: activity) != nil {
            throw RepositoryError.alreadyRegistered
        }

        let attendance = AttendanceEntity(context: context)

        attendance.id = UUID()
        attendance.status = "registered"
        attendance.registeredAt = Date()
        attendance.user = user
        attendance.activity = activity

        try save()

        print(
            "CoreData: user \(user.name ?? "") registered for \(activity.title ?? "")"
        )

        return attendance
    }

    // MARK: - Fetch

    func fetch(user: UserEntity) throws -> [AttendanceEntity] {
        let request = NSFetchRequest<AttendanceEntity>(
            entityName: "Attendance"
        )

        request.predicate = NSPredicate(
            format: "user == %@",
            user
        )

        request.sortDescriptors = [
            NSSortDescriptor(
                key: "registeredAt",
                ascending: false
            )
        ]

        let attendances = try context.fetch(request)

        print(
            "CoreData: fetched \(attendances.count) attendances for \(user.name ?? "")"
        )

        return attendances
    }

    func fetch(
        user: UserEntity,
        activity: ActivityEntity
    ) throws -> AttendanceEntity? {

        let request = NSFetchRequest<AttendanceEntity>(
            entityName: "Attendance"
        )

        request.predicate = NSPredicate(
            format: "user == %@ AND activity == %@",
            user,
            activity
        )

        request.fetchLimit = 1

        return try context.fetch(request).first
    }

    // MARK: - Delete

    func delete(_ attendance: AttendanceEntity) throws {
        context.delete(attendance)
        try save()

        print("CoreData: attendance deleted")
    }

    // MARK: - Save

    private func save() throws {
        guard context.hasChanges else {
            return
        }

        do {
            try context.save()
        } catch {
            throw RepositoryError.saveFailed(error)
        }
    }
}
