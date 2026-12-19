#!/usr/bin/env bash
# Builds FluidSynth (unmodified upstream source) as a shared library for GMFluidSynth and copies it into
# source/GMFluidSynth_gml/extensions/GMFluidSynth/source/third_party/fluidsynth/lib/<platform>.
#
#   tools/build_fluidsynth_unix.sh <platform> <fluidsynth source folder>
#
#   platform: macos                    universal (arm64 + x86_64) libfluidsynth.dylib, install name @loader_path
#             linux-x64                libfluidsynth.so (no version suffix in the name or SONAME)
#             android-<abi>            libfluidsynth.so for arm64-v8a, armeabi-v7a or x86_64 (needs ANDROID_NDK)
#             ios                      fluidsynth.framework for devices (ios-arm64) and the simulator (ios-simulator)
#
# The source is FluidSynth v2.6.3 (https://github.com/FluidSynth/fluidsynth/archive/refs/tags/v2.6.3.tar.gz).
# No audio/MIDI drivers, no glib (osal=cpp11), no libsndfile: GMFluidSynth does its own audio output and decodes SF3.
# Needs CMake 3.18+ and Ninja on PATH. Work files go to .build/ in the repository.
set -euo pipefail

PLATFORM="${1:?platform: macos | linux-x64 | android-<abi> | ios}"
SRC="$(cd "${2:?fluidsynth source folder}" && pwd)"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/source/GMFluidSynth_gml/extensions/GMFluidSynth/source/third_party/fluidsynth/lib"
WORK="$ROOT/.build/fluidsynth-$PLATFORM"
# __FILE__ must not put the folders of the computer that builds into the library
export CFLAGS="${CFLAGS:-} -ffile-prefix-map=$SRC=fluidsynth -ffile-prefix-map=$ROOT=."
export CXXFLAGS="${CXXFLAGS:-} -ffile-prefix-map=$SRC=fluidsynth -ffile-prefix-map=$ROOT=."

COMMON=(-G Ninja -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -Dosal=cpp11
  -Denable-libsndfile=OFF -Denable-aufile=OFF -Denable-dbus=OFF -Denable-jack=OFF -Denable-ladspa=OFF
  -Denable-midishare=OFF -Denable-network=OFF -Denable-ipv6=OFF -Denable-oss=OFF -Denable-dsound=OFF
  -Denable-wasapi=OFF -Denable-waveout=OFF -Denable-winmidi=OFF -Denable-sdl3=OFF -Denable-pulseaudio=OFF
  -Denable-pipewire=OFF -Denable-readline=OFF -Denable-openmp=OFF -Denable-alsa=OFF -Denable-systemd=OFF
  -Denable-coreaudio=OFF -Denable-coremidi=OFF -Denable-framework=OFF -Denable-portaudio=OFF
  -Denable-opensles=OFF -Denable-oboe=OFF -Denable-libinstpatch=OFF -Denable-threads=ON)

build() # <work dir> <extra cmake args...>
{
  local dir="$1"; shift
  rm -rf "$dir"
  cmake -S "$SRC" -B "$dir" "${COMMON[@]}" "$@"
  cmake --build "$dir" --target libfluidsynth
}

real_lib() # <dir> <glob>: the real file behind the versioned symlinks
{
  local f
  f="$(ls "$1"/$2 | head -n 1)"
  while [ -L "$f" ]; do f="$(dirname "$f")/$(readlink "$f")"; done
  echo "$f"
}

case "$PLATFORM" in
  macos)
    build "$WORK" -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64" -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
    mkdir -p "$OUT/macos"
    cp "$(real_lib "$WORK/src" 'libfluidsynth*.dylib')" "$OUT/macos/libfluidsynth.dylib"
    install_name_tool -id @loader_path/libfluidsynth.dylib "$OUT/macos/libfluidsynth.dylib"
    codesign --force --sign - "$OUT/macos/libfluidsynth.dylib" 2>/dev/null || true
    lipo -info "$OUT/macos/libfluidsynth.dylib"
    otool -L "$OUT/macos/libfluidsynth.dylib"
    ;;

  linux-x64)
    # No version in the file name or SONAME: GameMaker copies one file next to the game
    build "$WORK" -DCMAKE_PLATFORM_NO_VERSIONED_SONAME=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON
    mkdir -p "$OUT/linux-x64"
    cp "$(real_lib "$WORK/src" 'libfluidsynth.so*')" "$OUT/linux-x64/libfluidsynth.so"
    strip --strip-unneeded "$OUT/linux-x64/libfluidsynth.so" || true
    readelf -d "$OUT/linux-x64/libfluidsynth.so" | grep -E 'NEEDED|SONAME'
    ;;

  android-*)
    ABI="${PLATFORM#android-}"
    : "${ANDROID_NDK:?set ANDROID_NDK to the NDK folder}"
    build "$WORK" -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK/build/cmake/android.toolchain.cmake" \
      -DANDROID_ABI="$ABI" -DANDROID_PLATFORM=android-21 -DANDROID_STL=c++_static \
      -DCMAKE_PLATFORM_NO_VERSIONED_SONAME=ON -DCMAKE_SHARED_LINKER_FLAGS="-Wl,-z,max-page-size=16384"
    mkdir -p "$OUT/android-$ABI"
    cp "$(real_lib "$WORK/src" 'libfluidsynth.so*')" "$OUT/android-$ABI/libfluidsynth.so"
    STRIP="$(ls "$ANDROID_NDK"/toolchains/llvm/prebuilt/*/bin/llvm-strip* | head -n 1)"
    "$STRIP" --strip-unneeded "$OUT/android-$ABI/libfluidsynth.so"
    ;;

  ios)
    # A dynamic framework (LGPL: the app embeds it as a replaceable library). Device and simulator slices.
    for SDK in iphoneos iphonesimulator; do
      if [ "$SDK" = iphoneos ]; then ARCHS="arm64"; DEST="ios-arm64"; else ARCHS="arm64;x86_64"; DEST="ios-simulator"; fi
      build "$WORK-$SDK" -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT="$SDK" -DCMAKE_OSX_ARCHITECTURES="$ARCHS" \
        -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 -Denable-framework=OFF -DCMAKE_MACOSX_BUNDLE=OFF
      FW="$OUT/$DEST/fluidsynth.framework"
      rm -rf "$FW"; mkdir -p "$FW/Headers"
      cp "$(real_lib "$WORK-$SDK/src" 'libfluidsynth*.dylib')" "$FW/fluidsynth"
      install_name_tool -id @rpath/fluidsynth.framework/fluidsynth "$FW/fluidsynth"
      cp -R "$ROOT/source/GMFluidSynth_gml/extensions/GMFluidSynth/source/third_party/fluidsynth/include/." "$FW/Headers/"
      cat > "$FW/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>fluidsynth</string>
  <key>CFBundleIdentifier</key><string>org.fluidsynth.fluidsynth</string>
  <key>CFBundleName</key><string>fluidsynth</string>
  <key>CFBundlePackageType</key><string>FMWK</string>
  <key>CFBundleShortVersionString</key><string>2.6.3</string>
  <key>CFBundleVersion</key><string>2.6.3</string>
  <key>MinimumOSVersion</key><string>13.0</string>
</dict></plist>
PLIST
      codesign --force --sign - "$FW" 2>/dev/null || true
      lipo -info "$FW/fluidsynth"
    done
    # One drop-in for the game's Xcode project (Embed & Sign): device + simulator
    rm -rf "$OUT/ios/fluidsynth.xcframework"; mkdir -p "$OUT/ios"
    xcodebuild -create-xcframework -framework "$OUT/ios-arm64/fluidsynth.framework" \
      -framework "$OUT/ios-simulator/fluidsynth.framework" -output "$OUT/ios/fluidsynth.xcframework"
    ;;

  *) echo "unknown platform: $PLATFORM" >&2; exit 2 ;;
esac
echo "FluidSynth for $PLATFORM is in $OUT"
