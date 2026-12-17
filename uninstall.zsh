#!/usr/bin/env zsh
emulate -L zsh
setopt err_exit no_unset pipe_fail

readonly APP_NAME="export-reminders"
readonly BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
readonly TARGET_BIN="$BIN_DIR/$APP_NAME"
readonly SCRIPT_DIR="${0:A:h}"
readonly BUILD_DIR="$SCRIPT_DIR/build"

if [[ -e "$TARGET_BIN" || -L "$TARGET_BIN" ]]; then
  rm -f "$TARGET_BIN"
  print -r -- "已卸载: $TARGET_BIN"
else
  print -r -- "未找到已安装的程序: $TARGET_BIN"
fi

if [[ -d "$BUILD_DIR" ]]; then
  rm -rf "$BUILD_DIR"
  print -r -- "已清理构建目录: $BUILD_DIR"
fi
