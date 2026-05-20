import SwiftUI

struct ImageCardView: View {
    let item: ClipboardItem
    var onCopy: (() -> Void)?
    var onEditNote: (() -> Void)?
    @EnvironmentObject var dataStore: DataStore

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // Thumbnail
            if let path = item.imagePath, let image = ImageStore.shared.load(path) {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.secondary.opacity(0.2))
                    .frame(width: 48, height: 48)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.secondary)
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("图片")
                    .font(.system(size: 13))

                Text(formatClipboardDate(item.timestamp))
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                if let note = item.note, !note.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "note.text")
                            .font(.system(size: 10))
                            .foregroundColor(Color(red: 0.29, green: 0.62, blue: 1.0))
                        Text(note)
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
}
