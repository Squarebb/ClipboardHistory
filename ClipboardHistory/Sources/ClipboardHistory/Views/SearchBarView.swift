import SwiftUI

struct SearchBarView: View {
    @EnvironmentObject var dataStore: DataStore
    @State private var query: String = ""

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12))
                .foregroundColor(.secondary)

            TextField("搜索文字内容...", text: $query)
                .font(.system(size: 13))
                .textFieldStyle(.plain)
                .onChange(of: query) { _, newValue in
                    dataStore.searchQuery = newValue
                    dataStore.reloadItems()
                }

            if !query.isEmpty {
                Button(action: {
                    query = ""
                    dataStore.searchQuery = ""
                    dataStore.reloadItems()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
}
