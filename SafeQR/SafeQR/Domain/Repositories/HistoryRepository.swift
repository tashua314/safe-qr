import CoreData

final class HistoryRepository: HistoryRepositoryProtocol {
    private static let maxHistoryCount = 50
    private let coreDataStack: CoreDataStack

    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }

    /// 検索や上限処理の途中で失敗した場合も、次の操作に未保存の編集を残さない。
    private func write(_ changes: (NSManagedObjectContext) throws -> Void) throws {
        let context = try coreDataStack.availableContext()
        do {
            try changes(context)
            try coreDataStack.saveContext()
        } catch {
            context.rollback()
            throw error
        }
    }

    func saveEvaluation(_ result: URLEvaluationResult, isScan: Bool) throws {
        if isScan {
            var record = ScanRecord(
                url: result.url, safety: result.safetyLevel, domainHash: ScanRecord.generateDomainHash(from: result.url)
            )
            record.verification = result.evaluationMethod.verification
            try upsertScanRecord(record)
        } else {
            // 履歴からの再評価は、拒否しても最新の警告を残す。削除済みの行を復活させない。
            try write { context in
                guard let entity = try existing(result.url, in: context) else { throw HistoryError.missingRecord }
                entity.safety = result.safetyLevel.rawValue
                entity.verification = result.evaluationMethod.verification.rawValue
            }
        }
    }

    func recordOpening(url: String) throws {
        try write { context in
            guard let entity = try existing(url, in: context) else { throw HistoryError.missingRecord }
            if entity.openCount < Int32.max { entity.openCount += 1 }
        }
    }

    func upsertScanRecord(_ record: ScanRecord) throws {
        try write { context in
            let entity: ScanRecordEntity
            if let match = try existing(record.url, in: context) {
                entity = match
            } else {
                guard let inserted = NSEntityDescription.insertNewObject(
                    forEntityName: "ScanRecordEntity", into: context
                ) as? ScanRecordEntity else { throw HistoryError.invalidRecord }
                entity = inserted
                entity.id = record.id
                entity.url = record.url
                entity.domainHash = record.domainHash
                entity.visitCount = 0
            }
            entity.scannedAt = record.scannedAt
            entity.safety = record.safety.rawValue
            entity.verification = record.verification.rawValue
            if entity.scanCount < Int32.max { entity.scanCount += 1 }
            if let title = record.title { entity.title = title }
            if let favicon = record.favicon { entity.favicon = favicon }
            for old in try sortedRecords(context).dropFirst(Self.maxHistoryCount) {
                context.delete(old)
            }
        }
    }

    func saveRecord(url: String, safetyLevel: SafetyLevel, title: String?) throws {
        var record = ScanRecord(url: url, safety: safetyLevel, domainHash: ScanRecord.generateDomainHash(from: url))
        record.title = title
        try upsertScanRecord(record)
    }

    func updateTitle(url: String, title: String) throws {
        try write { context in
            try existing(url, in: context)?.title = title
        }
    }

    func getAllRecords() throws -> [ScanRecord] {
        try sortedRecords(coreDataStack.availableContext()).map(convert)
    }

    func fetchScanRecord(by id: UUID) throws -> ScanRecord? {
        try find(id, in: coreDataStack.availableContext()).map(convert)
    }

    func getRecordCount() throws -> Int {
        try coreDataStack.availableContext().count(for: ScanRecordEntity.fetchRequest())
    }

    func deleteRecord(with id: UUID) throws {
        try write { context in
            guard let entity = try find(id, in: context) else { throw HistoryError.missingRecord }
            context.delete(entity)
        }
    }

    func deleteAllRecords() throws {
        try write { context in
            for record in try sortedRecords(context) {
                context.delete(record)
            }
        }
    }

    private func sortedRecords(_ context: NSManagedObjectContext) throws -> [ScanRecordEntity] {
        let request = ScanRecordEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "scannedAt", ascending: false)]
        return try context.fetch(request)
    }

    private func existing(_ url: String, in context: NSManagedObjectContext) throws -> ScanRecordEntity? {
        let request = ScanRecordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "url == %@", url)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func find(_ id: UUID, in context: NSManagedObjectContext) throws -> ScanRecordEntity? {
        let request = ScanRecordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func convert(_ entity: ScanRecordEntity) throws -> ScanRecord {
        guard let id = entity.id, let url = entity.url, let scannedAt = entity.scannedAt,
              let level = SafetyLevel(rawValue: entity.safety) else {
            throw HistoryError.invalidRecord
        }
        var record = ScanRecord(url: url, safety: level, domainHash: entity.domainHash ?? "", id: id, scannedAt: scannedAt)
        record.title = entity.title
        record.favicon = entity.favicon
        record.legacyCount = entity.visitCount
        record.scanCount = entity.scanCount
        record.openCount = entity.openCount
        record.verification = entity.verification.flatMap(ScanRecord.Verification.init) ?? .unknown
        return record
    }
}
