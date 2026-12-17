#!/usr/bin/env zsh
emulate -L zsh
setopt err_exit no_unset pipe_fail

readonly SCRIPT_DIR="${0:A:h}"
readonly APP_NAME="export-reminders"
readonly SRC_FILE="$SCRIPT_DIR/src/main.swift"
readonly PLIST_FILE="$SCRIPT_DIR/src/Info.plist"
readonly BUILD_DIR="$SCRIPT_DIR/build"
readonly BUILD_BIN="$BUILD_DIR/$APP_NAME"
readonly BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
readonly TARGET_BIN="$BIN_DIR/$APP_NAME"

mkdir -p "$BUILD_DIR"

print -r -- "正在编译 $APP_NAME..."
swiftc -O \
  -framework EventKit \
  -framework AppKit \
  -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker "$PLIST_FILE" \
  "$SRC_FILE" -o "$BUILD_BIN"

codesign --force --sign - "$BUILD_BIN" >/dev/null 2>&1

install -d "$BIN_DIR"
install -m 755 "$BUILD_BIN" "$TARGET_BIN"

print -r -- "安装完成: $TARGET_BIN"
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
  print -r -- "提示: 当前 PATH 中未包含 $BIN_DIR，请将其加入 ~/.zshrc。"
fi
