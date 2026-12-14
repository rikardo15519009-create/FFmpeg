#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME}"
API=24
TC="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin"
OUT="$PWD/jarvis-dist"
mkdir -p "$OUT"
./configure --target-os=android --arch=aarch64 --enable-cross-compile \
  --cc="$TC/aarch64-linux-android${API}-clang" \
  --cxx="$TC/aarch64-linux-android${API}-clang++" \
  --ar="$TC/llvm-ar" --nm="$TC/llvm-nm" --ranlib="$TC/llvm-ranlib" \
  --strip="$TC/llvm-strip" --disable-shared --enable-static \
  --disable-ffplay --disable-doc --disable-autodetect --disable-gpl --disable-nonfree \
  --enable-pic --prefix="$OUT"
make -j"$(nproc)"
make install
for bin in ffmpeg ffprobe; do
  test -x "$OUT/bin/$bin"
  "$TC/llvm-readelf" -h "$OUT/bin/$bin" | grep -E 'AArch64'
  "$TC/llvm-readelf" -l "$OUT/bin/$bin" | grep -F '/system/bin/linker64'
done
