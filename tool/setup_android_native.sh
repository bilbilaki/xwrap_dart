#!/usr/bin/env bash
set -euo pipefail

PLUGIN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
XWRAP_ROOT="${XWRAP_ROOT:-$PLUGIN_ROOT/../xwrap}"
JNI_ROOT="$PLUGIN_ROOT/android/src/main/jniLibs"

abis=("arm64-v8a" "armeabi-v7a" "x86_64" "x86")
targets=("build-android-arm64" "build-android-arm" "build-android-amd64" "build-android-386")

if [[ ! -d "$XWRAP_ROOT" ]]; then
  echo "xwrap root not found: $XWRAP_ROOT"
  echo "Set XWRAP_ROOT to your xwrap repository path."
  exit 1
fi

mkdir -p "$JNI_ROOT"

for i in "${!abis[@]}"; do
  abi="${abis[$i]}"
  target="${targets[$i]}"
  src="$XWRAP_ROOT/dist/android/$abi/libxwrap.so"
  dst_dir="$JNI_ROOT/$abi"

  if [[ ! -f "$src" ]]; then
    echo "Missing $src. Building with 'make $target' in $XWRAP_ROOT"
    (
      cd "$XWRAP_ROOT"
      make "$target"
    )
  fi

  if [[ ! -f "$src" ]]; then
    echo "Failed to produce $src via target $target"
    exit 1
  fi

  mkdir -p "$dst_dir"
  cp -f "$src" "$dst_dir/libxwrap.so"
  echo "Installed $abi -> $dst_dir/libxwrap.so"
done

echo "Android native setup completed."
