# CLAUDE.md - 历史粘贴工具

## 项目概述

macOS 菜单栏历史剪贴板管理工具。自动记录用户复制的文字和图片，支持搜索、置顶、过期清理。

## 技术栈

- Swift 5.9+ / SwiftUI
- macOS 14 (Sonoma) 最低支持
- GRDB (SQLite) 数据存储
- SPM 依赖管理

## 标准文件路径

开发时请遵循以下规范文件：

| 文件 | 路径 | 内容 |
|------|------|------|
| 需求文档 | [requirements.md](docs/requirements.md) | 功能需求、UI 交互、非功能需求 |
| 技术规范 | [technical-spec.md](docs/technical-spec.md) | 技术栈、数据模型、数据库设计、方案选择 |
| 设计规范 | [design-spec.md](docs/design-spec.md) | 色彩、字体、布局、图标、动效 |
| 执行步骤 | [execution-steps.md](docs/execution-steps.md) | 分步开发计划，完成后打勾 |

## 开发工作流

### 开始开发前
1. 阅读 [docs/execution-steps.md](docs/execution-steps.md) 了解当前进度
2. 阅读对应的规范文件
3. 确认上一步已验证通过

### 开发中
1. 每完成一个 Step，在 [docs/execution-steps.md](docs/execution-steps.md) 中勾选对应项
2. 代码风格遵循 SwiftUI 原生模式，避免过度抽象
3. 新功能优先使用 Apple 原生 API

### 开发会话结束时
1. 在 `devlog/YYYY-MM-DD.md` 中记录：
   - 今日完成事项
   - 遇到的问题
   - 待办事项
   - 下一步计划
2. 更新 [docs/execution-steps.md](docs/execution-steps.md) 进度

## 项目结构

```
历史粘贴工具/
├── CLAUDE.md
├── docs/                  # 项目规范文档
├── devlog/                # 开发日志
└── ClipboardHistory/      # Xcode 项目
```

## 沟通规则

1. **全部使用中文回复**
2. **每次回复以固定称呼开头**：称呼用户为 `Charlie`
3. **需求模糊时先提问澄清**：在写代码前，先向 Charlie 确认需求细节，不做假设
4. **修改超过 3 个文件时先拆分**：将大任务拆成小任务，向 Charlie 沟通确认后再逐步执行
5. **被纠正后反思总结**：每次 Charlie 指出问题后，反思原因并制定避免再犯的计划

## 注意事项

- 所有数据仅本地存储，不涉及网络
- 用户为非技术背景，交互需简洁直观
- 每次只推进一步，验证后再继续
- 不要过度设计，三行类似代码好过提前抽象
