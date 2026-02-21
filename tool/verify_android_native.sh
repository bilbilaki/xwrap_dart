#!/usr/bin/env bash
set -euo pipefail

PLUGIN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JNI_ROOT="$PLUGIN_ROOT/android/src/main/jniLibs"

abis=("arm64-v8a" "armeabi-v7a" "x86_64" "x86")

for abi in "${abis[@]}"; do
  lib="$JNI_ROOT/$abi/libxwrap.so"
  if [[ ! -f "$lib" ]]; then
    echo "Missing: $lib"
    exit 1
  fi

  if command -v file >/dev/null 2>&1; then
    echo "$abi: $(file "$lib")"
  else
    echo "$abi: $lib"
  fi
done

echo "All required Android ABIs are present."
