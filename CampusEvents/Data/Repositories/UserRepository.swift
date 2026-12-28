//
//  UserRepository.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import CoreData

final class UserRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataManager.shared.context) {
        self.context = context
    }

    // MARK: - Create

    @discardableResult
    func create(
        name: String,
        faculty: String,
        group: String,
        course: Int16,
        email: String,
        role: String,
        avatarPath: String? = nil
    ) throws -> UserEntity {

        let user = UserEntity(context: context)

        user.id = UUID()
        user.name = name
        user.faculty = faculty
        user.group = group
        user.course = course
        user.email = email
        user.role = role
        user.avatarPath = avatarPath

        try save()

        print("CoreData: created user \(name)")

        return user
    }

    // MARK: - Read

    func fetchAll() throws -> [UserEntity] {
        let request = NSFetchRequest<UserEntity>(entityName: "User")

        request.sortDescriptors = [
            NSSortDescriptor(key: "name", ascending: true)
        ]

        let users = try context.fetch(request)

        print("CoreData: fetched \(users.count) users")

        return users
    }

    func fetch(by id: UUID) throws -> UserEntity? {
        let request = NSFetchRequest<UserEntity>(entityName: "User")
        request.predicate = NSPredicate(
            format: "id == %@",
            id as CVarArg
        )
        request.fetchLimit = 1

        let user = try context.fetch(request).first

        print("CoreData: fetched user by id \(id)")

        return user
    }

    // MARK: - Update

    func update(
        _ user: UserEntity,
        name: String,
        faculty: String,
        group: String,
        course: Int16,
        email: String,
        role: String,
        avatarPath: String?
    ) throws {

        user.name = name
        user.faculty = faculty
        user.group = group
        user.course = course
        user.email = email
        user.role = role
        user.avatarPath = avatarPath

        try save()

        print("CoreData: updated user \(name)")
    }

    // MARK: - Delete

    func delete(_ user: UserEntity) throws {
        context.delete(user)

        try save()

        print("CoreData: deleted user")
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
