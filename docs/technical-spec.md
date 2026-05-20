# 技术规范

## 技术栈

| 层面 | 选型 | 版本要求 |
|------|------|----------|
| 开发语言 | Swift | 5.9+ |
| UI 框架 | SwiftUI | macOS 14+ |
| 数据存储 | SQLite（GRDB） | 通过 SPM 引入 |
| 图片存储 | 文件系统 | ~/Library/Application Support/ |
| 依赖管理 | Swift Package Manager | Xcode 内置 |
| 最低系统 | macOS 14 (Sonoma) | - |

## 项目结构

```
ClipboardHistory/
├── ClipboardHistory.xcodeproj
└── ClipboardHistory/
    ├── App.swift                     # @main 入口
    ├── ClipboardMonitor.swift        # NSPasteboard 监听
    ├── DataStore.swift               # SQLite 数据库操作
    ├── SettingsManager.swift         # 用户设置管理
    ├── Models/
    │   └── ClipboardItem.swift       # 数据模型
    ├── Views/
    │   ├── MenuBarView.swift         # 菜单栏入口
    │   ├── HistoryPanelView.swift    # 历史面板主视图
    │   ├── TextCardView.swift        # 文字卡片
    │   ├── ImageCardView.swift       # 图片卡片
    │   ├── SearchBarView.swift       # 搜索栏
    │   ├── SettingsView.swift        # 设置面板
    │   └── EmptyStateView.swift      # 空状态视图
    └── Utils/
        ├── ImageStore.swift          # 图片文件管理
        └── DateFormatter+Ext.swift   # 时间格式化
```

## 数据模型

```swift
struct ClipboardItem: Identifiable, Codable {
    let id: UUID
    let type: ItemType          // text / image
    var content: String?        // 文字内容（type == text 时）
    var imagePath: String?      // 图片文件路径（type == image 时）
    let timestamp: Date         // 复制时间
    var isPinned: Bool          // 是否置顶
}

enum ItemType: String, Codable {
    case text
    case image
}
```

## 数据库设计

使用 GRDB (SQLite)，单表设计：

```sql
CREATE TABLE clipboard_items (
    id TEXT PRIMARY KEY,
    type TEXT NOT NULL,          -- "text" or "image"
    content TEXT,                -- 文字内容，图片时为 NULL
    image_path TEXT,             -- 图片路径，文字时为 NULL
    timestamp REAL NOT NULL,     -- TimeInterval since 1970
    is_pinned INTEGER DEFAULT 0  -- 0 = false, 1 = true
);

CREATE INDEX idx_timestamp ON clipboard_items(timestamp DESC);
CREATE INDEX idx_type ON clipboard_items(type);
```

## 剪贴板监听方案

使用 NSPasteboard 轮询方式：
- 每 0.5 秒检查一次剪贴板变化计数（changeCount）
- 当 changeCount 变化时，读取剪贴板内容
- 判断内容类型（字符串 / 图片）
- 与上一条记录比对去重
- 写入数据库

## 图片存储方案

- 图片以 PNG 格式保存到 `~/Library/Application Support/ClipboardHistory/Images/`
- 文件命名：`UUID.png`
- 数据库中存储相对路径
- 缩略图：SwiftUI Image 加载时自动缩放，不单独生成缩略图

## 设置存储

使用 UserDefaults：
- `storageDays: Int` — 储存天数（1/3/5，默认 3）
- `launchAtLogin: Bool` — 开机启动（默认 true）

## 过期清理策略

- 每次应用启动时执行一次清理
- 删除条件：非置顶 AND 时间戳 < (当前时间 - 储存天数)
- 同时删除对应的图片文件

## 开机启动方案

使用 SMAppService.mainApp：
- 注册为登录项
- 用户可在设置中开启/关闭

## 菜单栏方案

- 使用 NSStatusBar 创建菜单栏图标
- 图标尺寸：18x18 pt（适应菜单栏高度）
- 左键点击：切换 Popover 显示/隐藏
- 右键点击：显示 NSMenu（设置、退出等选项）
- Popover 失去焦点时自动关闭
