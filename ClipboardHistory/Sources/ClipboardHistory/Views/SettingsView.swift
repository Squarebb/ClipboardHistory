import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var dataStore: DataStore
    @StateObject private var settingsManager = SettingsManager.shared
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                Text("设置")
                    .font(.system(size: 15, weight: .semibold))

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(ClickableButtonStyle())
                .help("关闭设置")
            }

            // Storage duration
            VStack(alignment: .leading, spacing: 8) {
                Text("储存时长")
                    .font(.system(size: 13, weight: .medium))

                Picker("", selection: Binding(
                    get: { dataStore.storageDays },
                    set: { dataStore.setStorageDays($0) }
                )) {
                    Text("1 天").tag(1)
                    Text("3 天").tag(3)
                    Text("5 天").tag(5)
                }
                .pickerStyle(.segmented)
                .frame(width: 200)

                Text("超过时长的非置顶内容将自动清理")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }

            // Launch at login
            VStack(alignment: .leading, spacing: 8) {
                Text("开机启动")
                    .font(.system(size: 13, weight: .medium))

                Toggle("登录时自动启动", isOn: $settingsManager.launchAtLogin)
                    .font(.system(size: 13))
            }

            // Stats
            VStack(alignment: .leading, spacing: 4) {
                Text("统计信息")
                    .font(.system(size: 13, weight: .medium))

                Text("文字记录：\(dataStore.textCount) 条")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                Text("图片记录：\(dataStore.imageCount) 条")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(24)
        .frame(width: 280, height: 340)
    }
}
