# export-reminders

导出指定日期（默认当天）在 macOS「提醒事项」中已完成的事项，格式化为 Markdown 并复制到系统剪贴板。

## 目录结构

```text
.
├── src/
│   ├── main.swift      # 基于 EventKit 查询并写入剪贴板
│   └── Info.plist      # 声明提醒事项访问权限描述
├── install.zsh         # 编译、签名并安装到 XDG 目录
├── uninstall.zsh       # 从 XDG 目录卸载并清理 build/
└── .gitignore
```

## 安装与卸载

```zsh
# 安装到 ${XDG_BIN_HOME:-$HOME/.local/bin}/export-reminders
./install.zsh

# 卸载并清理构建产物
./uninstall.zsh
```

## 用法

```zsh
# 导出当天完成的提醒事项到剪贴板
export-reminders

# 导出指定日期完成的提醒事项到剪贴板
export-reminders 2026-12-17

# 查看帮助
export-reminders --help
```
