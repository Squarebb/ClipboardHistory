import SwiftUI

struct EmptyStateView: View {
    @EnvironmentObject var dataStore: DataStore

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: dataStore.selectedTab == .text
                  ? "doc.text"
                  : "photo.on.rectangle")
                .font(.system(size: 32))
                .foregroundColor(Color(red: 0.78, green: 0.78, blue: 0.80))

            Text(dataStore.selectedTab == .text
                 ? "暂无文字记录"
                 : "暂无图片记录")
                .font(.system(size: 13))
                .foregroundColor(.secondary)

            Text("复制内容后将自动出现在这里")
                .font(.system(size: 11))
                .foregroundColor(Color(red: 0.78, green: 0.78, blue: 0.80))
        }
        .padding(.vertical, 40)
    }
}
