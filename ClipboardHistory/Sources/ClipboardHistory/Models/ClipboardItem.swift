import Foundation
import GRDB

enum ItemType: String, Codable, DatabaseValueConvertible {
    case text
    case image
}

struct ClipboardItem: Identifiable, Codable {
    var id: UUID
    var type: ItemType
    var content: String?
    var imagePath: String?
    var timestamp: Date
    var isPinned: Bool
    var note: String?

    init(id: UUID = UUID(), type: ItemType, content: String? = nil, imagePath: String? = nil, timestamp: Date = Date(), isPinned: Bool = false, note: String? = nil) {
        self.id = id
        self.type = type
        self.content = content
        self.imagePath = imagePath
        self.timestamp = timestamp
        self.isPinned = isPinned
        self.note = note
    }
}

// MARK: - GRDB Record

extension ClipboardItem: FetchableRecord, PersistableRecord, TableRecord {
    static let databaseTableName = "clipboard_items"

    enum Columns: String, ColumnExpression {
        case id, type, content, imagePath, timestamp, isPinned, note
    }
}
