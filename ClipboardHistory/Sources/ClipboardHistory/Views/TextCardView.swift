import SwiftUI

struct TextCardView: View {
    let item: ClipboardItem
    var highlightKeyword: String = ""
    var onCopy: (() -> Void)?
    var onEditNote: (() -> Void)?
    var onEditContent: (() -> Void)?
    @EnvironmentObject var dataStore: DataStore

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(highlightedContent)
                    .font(.system(size: 13))
                    .lineLimit(3)
                    .foregroundColor(.primary)
                    .onTapGesture(count: 2) { onEditContent?() }

                Text(formatClipboardDate(item.timestamp))
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                if let note = item.note, !note.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "note.text")
                            .font(.system(size: 10))
                            .foregroundColor(Color(red: 0.29, green: 0.62, blue: 1.0))
                        Text(highlightedNote)
                            .font(.system(size: 11))
                            .foregroundColor(Color(red: 0.29, green: 0.62, blue: 1.0))
                            .lineLimit(2)
                    }
                    .padding(.top, 2)
                }
            }

            Spacer()

            // Note button
            Button(action: { onEditNote?() }) {
                Image(systemName: item.note?.isEmpty == false ? "note.text.badge.plus" : "note.text")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(ClickableButtonStyle())
            .help("添加备注")

            // Copy button
            Button(action: { onCopy?() }) {
                Image(systemName: "doc.on.doc")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(ClickableButtonStyle())
            .help("复制")

            // Pin button
            Button(action: { dataStore.togglePin(item) }) {
                Image(systemName: item.isPinned ? "pin.fill" : "pin")
                    .font(.system(size: 12))
                    .foregroundColor(item.isPinned ? .orange : .secondary)
            }
            .buttonStyle(ClickableButtonStyle())
            .help(item.isPinned ? "取消置顶" : "置顶")

            // Delete button
            Button(action: { dataStore.deleteItem(item) }) {
                Image(systemName: "trash")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(ClickableButtonStyle())
            .help("删除")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }

    // MARK: - Highlighted Text

    private var highlightedContent: AttributedString {
        highlightText(item.content ?? "", keyword: highlightKeyword)
    }

    private var highlightedNote: AttributedString {
        highlightText(item.note ?? "", keyword: highlightKeyword)
    }

    private func highlightText(_ text: String, keyword: String) -> AttributedString {
        var attributed = AttributedString(text)
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return attributed }

        let lowercased = text.lowercased()
        let keywordLower = trimmed.lowercased()
        var searchStart = lowercased.startIndex

        while let range = lowercased[searchStart...].range(of: keywordLower) {
            if let attributedRange = Range(range, in: attributed) {
                attributed[attributedRange].backgroundColor = Color(red: 0.84, green: 0.92, blue: 1.0)
            }
            searchStart = range.upperBound
        }

        return attributed
    }
}
