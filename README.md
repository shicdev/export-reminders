# export-reminders

A fast macOS CLI tool built with Swift and EventKit that exports completed Apple Reminders for a given date (today by default) as Markdown to standard output (`stdout`).

## Requirements

- macOS
- `swiftc` (Xcode or Xcode Command Line Tools, only needed when building from source)
- `zsh` (only needed for `install.zsh` / `uninstall.zsh`)

## Installation

### Via Homebrew

```zsh
brew install shicdev/tap/export-reminders
```

### From Source

```zsh
# Compile and install to ${XDG_BIN_HOME:-$HOME/.local/bin}/export-reminders
./install.zsh

# Uninstall the binary and remove build artifacts
./uninstall.zsh
```

Make sure `${XDG_BIN_HOME:-$HOME/.local/bin}` is in your `PATH` if building from source.

## Project Structure

```text
.
├── src/
│   ├── main.swift      # Queries EventKit and prints Markdown to stdout
│   └── Info.plist      # Embedded Reminders usage descriptions for macOS TCC
├── install.zsh         # Compiles, ad-hoc signs, and installs to XDG bin dir
├── uninstall.zsh       # Removes the installed binary and cleans build/
└── .gitignore
```

## Usage

```zsh
# Print reminders completed today to stdout
export-reminders

# Print reminders completed on a specific date to stdout
export-reminders 2026-12-17

# Copy to clipboard or save to a file via standard shell piping/redirection
export-reminders | pbcopy
export-reminders 2026-12-17 > done.md

# Show help
export-reminders --help
```

> On the first run, macOS will prompt for permission to access **Reminders**. Grant access in **System Settings → Privacy & Security → Reminders** if needed.
