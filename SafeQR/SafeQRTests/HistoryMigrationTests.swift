import CoreData
@testable import SafeQR
import XCTest

final class HistoryMigrationTests: XCTestCase {
    private let url = "https://migration.example.invalid/"

    private func evaluation(_ method: EvaluationMethod, _ level: SafetyLevel = .safe) -> URLEvaluationResult {
        URLEvaluationResult(
            id: UUID(), url: url, safetyLevel: level, evaluationMethod: method, responseTime: 1,
            detectedIssues: [], googleThreats: [], confirmEveryLink: false
        )
    }

    func testV1SQLiteMigrationAndRecheckKeepOriginalData() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = folder.appendingPathComponent("history.sqlite")
        let id = UUID()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        try createV1(store, id: id, date: date)
        let stack = CoreDataStack(storeURL: store)
        let repository = HistoryRepository(coreDataStack: stack)
        let legacy = try XCTUnwrap(repository.getAllRecords().first)
        XCTAssertEqual(legacy.id, id)
        XCTAssertEqual(legacy.scannedAt, date)
        XCTAssertEqual(legacy.url, url)
        XCTAssertEqual(legacy.title, "旧タイトル")
        XCTAssertEqual(legacy.legacyCount, 8)
        XCTAssertEqual(legacy.scanCount, 0)
        XCTAssertEqual(legacy.openCount, 0)
        XCTAssertEqual(legacy.safetyDisplayText, "確認状況不明")
        try repository.saveEvaluation(evaluation(.fallback), isScan: false)
        let rechecked = try XCTUnwrap(repository.getAllRecords().first)
        XCTAssertEqual(rechecked.safetyDisplayText, "外部未確認")
        XCTAssertEqual(rechecked.scannedAt, date)
        XCTAssertEqual(rechecked.scanCount, 0)
        XCTAssertEqual(rechecked.openCount, 0)
        try repository.saveEvaluation(evaluation(.local, .danger), isScan: true)
        try repository.saveEvaluation(evaluation(.cached), isScan: false)
        try repository.recordOpening(url: url)
        stack.viewContext.reset()
        let record = try XCTUnwrap(repository.getAllRecords().first)
        XCTAssertEqual(record.scanCount, 1)
        XCTAssertEqual(record.openCount, 1)
        XCTAssertEqual(record.verification, .cached)
        XCTAssertEqual(record.legacyCount, 8)
        XCTAssertEqual(record.title, "旧タイトル")
        let coordinator = stack.persistentContainer.persistentStoreCoordinator
        try coordinator.remove(XCTUnwrap(coordinator.persistentStores.first))
    }

    private func createV1(_ store: URL, id: UUID, date: Date) throws {
        let directory = try XCTUnwrap(Bundle(for: CoreDataStack.self).url(forResource: "SafeQR", withExtension: "momd"))
        let model = try XCTUnwrap(NSManagedObjectModel(contentsOf: directory.appendingPathComponent("SafeQR.mom")))
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
        let disk = try coordinator.addPersistentStore(type: .sqlite, at: store)
        let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        let row = NSEntityDescription.insertNewObject(forEntityName: "ScanRecordEntity", into: context)
        row.setValue(id, forKey: "id")
        row.setValue(date, forKey: "scannedAt")
        row.setValue(url, forKey: "url")
        row.setValue("旧タイトル", forKey: "title")
        row.setValue(8, forKey: "visitCount")
        try context.save()
        context.reset()
        try coordinator.remove(disk)
    }

    func testFailedSaveRollsBackAndUnavailableStoreDoesNotAppearEmpty() throws {
        let stack = FailingSaveStack()
        let repo = HistoryRepository(coreDataStack: stack)
        try repo.saveEvaluation(evaluation(.hybrid), isScan: true)
        let record = try XCTUnwrap(repo.getAllRecords().first)
        XCTAssertEqual(record.verification, .checked)
        XCTAssertEqual(record.scanCount, 1)
        XCTAssertEqual(record.openCount, 0)
        stack.shouldFail = true
        XCTAssertThrowsError(try repo.deleteAllRecords())
        XCTAssertThrowsError(try repo.recordOpening(url: url))
        XCTAssertThrowsError(try repo.saveEvaluation(evaluation(.fallback), isScan: true))
        XCTAssertFalse(stack.viewContext.hasChanges)
        XCTAssertEqual(try repo.getAllRecords().first?.id, record.id)
        XCTAssertEqual(try repo.getAllRecords().first?.verification, .checked)
        XCTAssertEqual(try repo.getAllRecords().first?.scanCount, 1)
        XCTAssertEqual(try repo.getAllRecords().first?.openCount, 0)
        let coordinator = try XCTUnwrap(stack.viewContext.persistentStoreCoordinator)
        try coordinator.remove(XCTUnwrap(coordinator.persistentStores.first))
        XCTAssertThrowsError(try repo.getAllRecords())
        XCTAssertThrowsError(try repo.deleteAllRecords())
        XCTAssertThrowsError(try repo.getRecordCount())
    }
}

private final class FailingSaveStack: TestCoreDataStack {
    var shouldFail = false

    override func saveContext() throws {
        if shouldFail { throw HistoryError.unavailable }
        try super.saveContext()
    }
}
