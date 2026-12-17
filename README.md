# export-reminders

A fast macOS CLI tool built with Swift and EventKit that exports completed Apple Reminders for a given date (today by default) as Markdown and copies the result to the system clipboard.

## Requirements

- macOS
- `swiftc` (Xcode or Xcode Command Line Tools)
- `zsh`

## Project Structure

```text
.
├── src/
│   ├── main.swift      # Queries EventKit and writes Markdown to the clipboard
│   └── Info.plist      # Embedded Reminders usage descriptions for macOS TCC
├── install.zsh         # Compiles, ad-hoc signs, and installs to XDG bin dir
├── uninstall.zsh       # Removes the installed binary and cleans build/
└── .gitignore
```

## Installation & Uninstallation

```zsh
# Compile and install to ${XDG_BIN_HOME:-$HOME/.local/bin}/export-reminders
./install.zsh

# Uninstall the binary and remove build artifacts
./uninstall.zsh
```

Make sure `${XDG_BIN_HOME:-$HOME/.local/bin}` is in your `PATH`.

## Usage

```zsh
# Export reminders completed today to the clipboard
export-reminders

# Export reminders completed on a specific date to the clipboard
export-reminders 2026-12-17

# Show help
export-reminders --help
```

> On the first run, macOS will prompt for permission to access **Reminders**. Grant access in **System Settings → Privacy & Security → Reminders** if needed.
