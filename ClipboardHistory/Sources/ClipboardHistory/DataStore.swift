import Foundation
import GRDB

final class DataStore: ObservableObject {
    static let shared = DataStore()

    @Published var items: [ClipboardItem] = []
    @Published var selectedTab: ItemType = .text
    @Published var searchQuery: String = ""
    @Published var storageDays: Int = 3

    private var dbQueue: DatabaseQueue?

    private init() {
        setupDatabase()
        loadSettings()
        cleanupExpiredItems()
        reloadItems()
    }

    // MARK: - Database Setup

    private func setupDatabase() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dbDir = appSupport.appendingPathComponent("ClipboardHistory")
        try? FileManager.default.createDirectory(at: dbDir, withIntermediateDirectories: true)

        let dbPath = dbDir.appendingPathComponent("history.sqlite").path
        dbQueue = try? DatabaseQueue(path: dbPath)

        try? dbQueue?.write { db in
            try db.create(table: ClipboardItem.databaseTableName, ifNotExists: true) { t in
                t.column(ClipboardItem.Columns.id.rawValue, .text).primaryKey()
                t.column(ClipboardItem.Columns.type.rawValue, .text).notNull()
                t.column(ClipboardItem.Columns.content.rawValue, .text)
                t.column(ClipboardItem.Columns.imagePath.rawValue, .text)
                t.column(ClipboardItem.Columns.timestamp.rawValue, .double).notNull()
                t.column(ClipboardItem.Columns.isPinned.rawValue, .integer).defaults(to: 0)
            }

            try db.create(index: "idx_timestamp", on: ClipboardItem.databaseTableName, columns: [ClipboardItem.Columns.timestamp.rawValue], ifNotExists: true)
            try db.create(index: "idx_type", on: ClipboardItem.databaseTableName, columns: [ClipboardItem.Columns.type.rawValue], ifNotExists: true)

            // Migration: add note column if missing
            let cols = try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('clipboard_items')")
            if !cols.contains(ClipboardItem.Columns.note.rawValue) {
                try db.alter(table: ClipboardItem.databaseTableName) { t in
                    t.add(column: ClipboardItem.Columns.note.rawValue, .text)
                }
            }
        }
    }

    // MARK: - Settings

    private func loadSettings() {
        let days = UserDefaults.standard.integer(forKey: "storageDays")
        if days > 0 {
            storageDays = days
        }
    }

    func setStorageDays(_ days: Int) {
        storageDays = days
        UserDefaults.standard.set(days, forKey: "storageDays")
    }

    // MARK: - CRUD

    func addItem(type: ItemType, content: String? = nil, imagePath: String? = nil) {
        let item = ClipboardItem(
            id: UUID(),
            type: type,
            content: content,
            imagePath: imagePath,
            timestamp: Date(),
            isPinned: false
        )

        try? dbQueue?.write { db in
            try item.insert(db)
        }

        reloadItems()
    }

    func deleteItem(_ item: ClipboardItem) {
        if item.type == .image, let path = item.imagePath {
            ImageStore.shared.delete(path)
        }

        _ = try? dbQueue?.write { db in
            try item.delete(db)
        }

        reloadItems()
    }

    func togglePin(_ item: ClipboardItem) {
        var updated = item
        updated.isPinned.toggle()

        try? dbQueue?.write { db in
            try updated.update(db)
        }

        reloadItems()
    }

    func updateNote(_ item: ClipboardItem, note: String) {
        var updated = item
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.note = trimmed.isEmpty ? nil : trimmed

        try? dbQueue?.write { db in
            try updated.update(db)
        }

        reloadItems()
    }

    func updateContent(_ item: ClipboardItem, content: String) {
        var updated = item
        updated.content = content

        try? dbQueue?.write { db in
            try updated.update(db)
        }

        reloadItems()
    }

    func clearAllNonPinned() {
        let nonPinned = items.filter { !$0.isPinned }
        for item in nonPinned where item.type == .image {
            if let path = item.imagePath {
                ImageStore.shared.delete(path)
            }
        }

        _ = try? dbQueue?.write { db in
            try ClipboardItem
                .filter(ClipboardItem.Columns.isPinned == 0)
                .deleteAll(db)
        }

        reloadItems()
    }

    func reloadItems() {
        guard let dbQueue = dbQueue else { return }

        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentTab = selectedTab

        let fetched: [ClipboardItem] = (try? dbQueue.read { db in
            var request = ClipboardItem
                .filter(ClipboardItem.Columns.type == currentTab)
                .order(ClipboardItem.Columns.isPinned.desc, ClipboardItem.Columns.timestamp.desc)

            if !query.isEmpty {
                request = request.filter(
                    ClipboardItem.Columns.content.like("%\(query)%") ||
                    ClipboardItem.Columns.note.like("%\(query)%")
                )
            }

            return try request.fetchAll(db)
        }) ?? []

        DispatchQueue.main.async { [weak self] in
            self?.items = fetched
        }
    }

    // MARK: - Cleanup

    func cleanupExpiredItems() {
        let cutoff = Date().addingTimeInterval(-Double(storageDays * 24 * 60 * 60))

        _ = try? dbQueue?.write { db in
            let expired = try ClipboardItem
                .filter(ClipboardItem.Columns.isPinned == 0 && ClipboardItem.Columns.timestamp < cutoff)
                .fetchAll(db)

            for item in expired where item.type == .image {
                if let path = item.imagePath {
                    ImageStore.shared.delete(path)
                }
            }

            try ClipboardItem
                .filter(ClipboardItem.Columns.isPinned == 0 && ClipboardItem.Columns.timestamp < cutoff)
                .deleteAll(db)
        }
    }

    // MARK: - Stats

    var totalCount: Int {
        items.count
    }

    var textCount: Int {
        items.filter { $0.type == .text }.count
    }

    var imageCount: Int {
        items.filter { $0.type == .image }.count
    }
}
