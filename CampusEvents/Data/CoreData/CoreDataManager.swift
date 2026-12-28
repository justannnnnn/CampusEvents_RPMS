//
//  CoreDataManager.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import CoreData

final class CoreDataManager {

    static let shared = CoreDataManager()

    let persistentContainer: NSPersistentContainer

    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    private init() {
        persistentContainer = NSPersistentContainer(
            name: "CampusEvents"
        )

        persistentContainer.loadPersistentStores { _, error in
            if let error = error {
                fatalError(
                    "CoreData initialization failed: \(error.localizedDescription)"
                )
            }
        }

        context.automaticallyMergesChangesFromParent = true
    }

    func saveContext() {
        guard context.hasChanges else {
            return
        }

        do {
            try context.save()
            print("CoreData: changes saved successfully")
        } catch {
            print("CoreData save error: \(error.localizedDescription)")
        }
    }
}
