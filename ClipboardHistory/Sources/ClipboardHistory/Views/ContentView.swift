import SwiftUI

struct ContentView: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var showSettings = false
    @State private var showClearConfirmation = false
    @State private var showCopyToast = false
    @State private var editingNoteItem: ClipboardItem?
    @State private var noteText: String = ""
    @State private var editingContentItem: ClipboardItem?
    @State private var editingContentText: String = ""

    var body: some View {
        ZStack {
            if showSettings {
                SettingsView(onDismiss: { showSettings = false })
                    .environmentObject(dataStore)
                    .transition(.opacity)
            } else {
                mainContent
                    .transition(.opacity)
            }

            if showClearConfirmation {
                confirmationOverlay
                    .transition(.opacity)
            }

            // Copy toast
            if showCopyToast {
                copyToastView
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(10)
            }

            // Note editor
            if editingNoteItem != nil {
                noteEditorOverlay
                    .transition(.opacity)
                    .zIndex(10)
            }

            // Content editor
            if editingContentItem != nil {
                contentEditorOverlay
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .frame(width: 320, height: 500)
        .animation(.easeInOut(duration: 0.15), value: showSettings)
        .animation(.easeInOut(duration: 0.1), value: showClearConfirmation)
        .animation(.easeInOut(duration: 0.2), value: showCopyToast)
        .animation(.easeInOut(duration: 0.1), value: editingNoteItem != nil)
        .animation(.easeInOut(duration: 0.1), value: editingContentItem != nil)
    }

    // MARK: - Copy Toast

    private var copyToastView: some View {
        VStack {
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.green)
                Text("已复制")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.black.opacity(0.8))
            )
            .padding(.bottom, 20)
        }
    }

    // MARK: - Confirmation Overlay

    private var confirmationOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .onTapGesture {}

            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 28))
                    .foregroundColor(.orange)

                Text("确认清空")
                    .font(.system(size: 14, weight: .semibold))

                Text("将删除所有非置顶的历史记录，此操作不可撤销。")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 12) {
                    Button(action: { showClearConfirmation = false }) {
                        Text("取消")
                            .font(.system(size: 13, weight: .medium))
                            .frame(width: 80, height: 28)
                    }
                    .buttonStyle(DialogButtonStyle())
                    .cornerRadius(6)

                    Button(action: {
                        showClearConfirmation = false
                        dataStore.clearAllNonPinned()
                    }) {
                        Text("清空")
                            .font(.system(size: 13, weight: .medium))
                            .frame(width: 80, height: 28)
                            .foregroundColor(.white)
                    }
                    .buttonStyle(DialogButtonStyle(isDestructive: true))
                    .cornerRadius(6)
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(NSColor.windowBackgroundColor))
                    .shadow(color: .black.opacity(0.15), radius: 16, y: 4)
            )
        }
    }

    // MARK: - Note Editor Overlay

    private var noteEditorOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .onTapGesture { closeNoteEditor() }

            VStack(spacing: 16) {
                Image(systemName: "note.text")
                    .font(.system(size: 24))
                    .foregroundColor(Color(red: 0.29, green: 0.62, blue: 1.0))

                Text("添加备注")
                    .font(.system(size: 14, weight: .semibold))

                TextField("输入备注内容...", text: $noteText)
                    .font(.system(size: 13))
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(6)
                    .frame(width: 220)

                HStack(spacing: 12) {
                    Button(action: { closeNoteEditor() }) {
                        Text("取消")
                            .font(.system(size: 13, weight: .medium))
                            .frame(width: 80, height: 28)
                    }
                    .buttonStyle(DialogButtonStyle())
                    .cornerRadius(6)

                    Button(action: { saveNote() }) {
                        Text("保存")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 28)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(red: 0.29, green: 0.62, blue: 1.0))
                            )
                    }
                    .buttonStyle(ClickableButtonStyle())
                    .cornerRadius(6)
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(NSColor.windowBackgroundColor))
                    .shadow(color: .black.opacity(0.15), radius: 16, y: 4)
            )
        }
    }

    private func showNoteEditor(for item: ClipboardItem) {
        editingNoteItem = item
        noteText = item.note ?? ""
    }

    private func closeNoteEditor() {
        editingNoteItem = nil
        noteText = ""
    }

    private func saveNote() {
        guard let item = editingNoteItem else { return }
        dataStore.updateNote(item, note: noteText)
        closeNoteEditor()
    }

    // MARK: - Content Editor Overlay

    private var contentEditorOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .onTapGesture { closeContentEditor() }

            VStack(spacing: 16) {
                Image(systemName: "pencil.line")
                    .font(.system(size: 24))
                    .foregroundColor(Color(red: 0.29, green: 0.62, blue: 1.0))

                Text("编辑文字")
                    .font(.system(size: 14, weight: .semibold))

                TextEditor(text: $editingContentText)
                    .font(.system(size: 13))
                    .frame(width: 240, height: 100)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(6)

                HStack(spacing: 12) {
                    Button(action: { closeContentEditor() }) {
                        Text("取消")
                            .font(.system(size: 13, weight: .medium))
                            .frame(width: 80, height: 28)
                    }
                    .buttonStyle(DialogButtonStyle())
                    .cornerRadius(6)

                    Button(action: { saveContent() }) {
                        Text("保存")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 28)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(red: 0.29, green: 0.62, blue: 1.0))
                            )
                    }
                    .buttonStyle(ClickableButtonStyle())
                    .cornerRadius(6)
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(NSColor.windowBackgroundColor))
                    .shadow(color: .black.opacity(0.15), radius: 16, y: 4)
            )
        }
    }

    private func showContentEditor(for item: ClipboardItem) {
        editingContentItem = item
        editingContentText = item.content ?? ""
    }

    private func closeContentEditor() {
        editingContentItem = nil
        editingContentText = ""
    }

    private func saveContent() {
        guard let item = editingContentItem else { return }
        let trimmed = editingContentText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        dataStore.updateContent(item, content: trimmed)
        closeContentEditor()
    }

    // MARK: - Main Content

    private var mainContent: some View {
        VStack(spacing: 0) {
            Picker("分类", selection: $dataStore.selectedTab) {
                Label("文字", systemImage: "text.alignleft").tag(ItemType.text)
                Label("图片", systemImage: "photo").tag(ItemType.image)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .onChange(of: dataStore.selectedTab) { _, _ in
                dataStore.reloadItems()
            }

            SearchBarView()
                .padding(.horizontal, 12)
                .padding(.bottom, 8)

            if dataStore.items.isEmpty {
                Spacer()
                EmptyStateView()
                Spacer()
            } else {
                List {
                    ForEach(dataStore.items) { item in
                        if item.type == .text {
                            TextCardView(
                                item: item,
                                highlightKeyword: dataStore.searchQuery,
                                onCopy: { copyWithFeedback(item) },
                                onEditNote: { showNoteEditor(for: item) },
                                onEditContent: { showContentEditor(for: item) }
                            )
                            .onTapGesture { copyWithFeedback(item) }
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.visible)
                        } else {
                            ImageCardView(
                                item: item,
                                onCopy: { copyWithFeedback(item) },
                                onEditNote: { showNoteEditor(for: item) }
                            )
                            .onTapGesture { copyWithFeedback(item) }
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.visible)
                        }
                    }
                }
                .listStyle(.plain)
            }

            bottomBar
        }
    }

    private var bottomBar: some View {
        HStack {
            Text("共 \(dataStore.totalCount) 条")
                .font(.system(size: 11))
                .foregroundColor(.secondary)

            Spacer()

            Button(action: { showClearConfirmation = true }) {
                Image(systemName: "xmark.bin")
                    .font(.system(size: 13))
            }
            .buttonStyle(ClickableButtonStyle())
            .help("清空所有非置顶内容")

            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape")
                    .font(.system(size: 13))
            }
            .buttonStyle(ClickableButtonStyle())
            .help("设置")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Copy

    private func copyWithFeedback(_ item: ClipboardItem) {
        copyToPasteboard(item)
        showCopyToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showCopyToast = false
        }
    }

    private func copyToPasteboard(_ item: ClipboardItem) {
        ClipboardMonitor.shared.skipNextChange = true
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        switch item.type {
        case .text:
            if let content = item.content {
                pasteboard.setString(content, forType: .string)
            }
        case .image:
            if let path = item.imagePath, let image = ImageStore.shared.load(path) {
                pasteboard.writeObjects([image])
            }
        }
    }
}
