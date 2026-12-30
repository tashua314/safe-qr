import CoreData

/// 履歴が開けない場合もストアを作り直さず、スキャナを使える状態に保つ。
class CoreDataStack {
    static let shared = CoreDataStack()
    private let storeURL: URL?

    init(storeURL: URL? = nil) {
        self.storeURL = storeURL
    }

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "SafeQR")
        for description in container.persistentStoreDescriptions {
            if let storeURL { description.url = storeURL }
            description.shouldAddStoreAsynchronously = false
            description.shouldMigrateStoreAutomatically = true
            description.shouldInferMappingModelAutomatically = true
        }
        container.loadPersistentStores { _, error in
            if let error {
                AppLog.error(.coreDataLoadFailed, code: (error as NSError).code)
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return container
    }()

    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    func availableContext() throws -> NSManagedObjectContext {
        let context = viewContext
        guard context.persistentStoreCoordinator?.persistentStores.isEmpty == false else {
            throw HistoryError.unavailable
        }
        return context
    }

    func saveContext() throws {
        let context = try availableContext()
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            AppLog.error(.coreDataSaveFailed, code: (error as NSError).code)
            throw error
        }
    }
}

enum HistoryError: Error {
    case unavailable, missingRecord, invalidRecord
}
