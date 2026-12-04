#!/usr/bin/env bash

# Builds a lightweight AppImage that relies on the system libraries at
# runtime: python3-gi, GTK4, libadwaita >= 1.7 (required by the UI),
# GStreamer with codecs (video preview) and the ffmpeg/ffprobe tools
# (conversion). The AppRun below checks them at startup.
#
# Requirements on the build machine:
#   meson, ninja, gettext (msgfmt), glib-compile-schemas, python3-gi,
#   GTK4 and libadwaita (dev files not needed), desktop-file-utils and
#   appstream (only for 'meson test'), rsvg-convert (librsvg2-bin) and curl.
#   'appimagetool' is downloaded automatically, FUSE is not needed.

set -euo pipefail
cd "$(dirname "$0")/.."

APP_ID="tech.digiroad.ImageFlow"
APP_VERSION="$(sed -nE "s/^[[:space:]]*version: '([^']+)'.*/\\1/p" \
  meson.build | head -n 1)"

ARCH="${ARCH:-x86_64}"
ARCH_STR="x64"
BUILD_DIR=".appimage-build"
APP_DIR="$BUILD_DIR/AppDir"
TOOL_DIR="packaging"
APPIMAGETOOL="$TOOL_DIR/appimagetool-$ARCH.AppImage"
URL="https://github.com/AppImage/appimagetool/releases/download/continuous"

OUTPUT="${TOOL_DIR}/ImageFlow_${APP_VERSION}_${ARCH_STR}.AppImage"

# build and install into the AppDir (always a clean build tree)
rm -rf "$BUILD_DIR/meson" "$APP_DIR"
meson setup "$BUILD_DIR/meson" --prefix=/usr
meson compile -C "$BUILD_DIR/meson"
meson install -C "$BUILD_DIR/meson" --destdir "$(pwd)/$APP_DIR"

# compile gsettings schemas inside the AppDir
glib-compile-schemas "$APP_DIR/usr/share/glib-2.0/schemas"

# AppRun: the installed launcher uses absolute /usr/share paths, which do
# not exist inside the mounted AppImage; the paths are rewritten at runtime;
# the absence of the dependencies required to run the program is reported
cat > "$APP_DIR/AppRun" <<'APPRUN'
#!/bin/bash
HERE="$(dirname "$(readlink -f "${0}")")"
export XDG_DATA_DIRS="${HERE}/usr/share${XDG_DATA_DIRS:+:${XDG_DATA_DIRS}}"

if ! command -v python3 >/dev/null 2>&1; then
    echo 'ImageFlow: python3 is required to run the application' >&2
    exit 1
fi
if ! python3 -c '
import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw
raise SystemExit(0 if (Adw.get_major_version(), Adw.get_minor_version())
                 >= (1, 7) else 1)' 2>/dev/null; then
    echo 'ImageFlow: python3-gi with GTK4 and libadwaita >= 1.7' \
         'is required to run the application' >&2
    exit 1
fi
if ! command -v ffmpeg >/dev/null 2>&1 \
        || ! command -v ffprobe >/dev/null 2>&1; then
    echo 'ImageFlow: ffmpeg, ffprobe are required to convert video files' >&2
    exit 1
fi

LAUNCHER="$(mktemp)"
sed "s|'/usr/share|'$HERE/usr/share|g" \
    "$HERE/usr/bin/imageflow" > "$LAUNCHER"
chmod +x "$LAUNCHER"

python3 "$LAUNCHER" "$@"
status=$?
rm -f "$LAUNCHER"
exit $status
APPRUN
chmod +x "$APP_DIR/AppRun"

# appimagetool looks for '<app name>.desktop' at the AppDir root;
# AppImages don't use DBus activation, so DBusActivatable is dropped
cp "$APP_DIR/usr/share/applications/$APP_ID.desktop" \
   "$APP_DIR/ImageFlow.desktop"
sed -i '/^DBusActivatable=/d' "$APP_DIR/ImageFlow.desktop"

# a PNG icon at the AppDir root is used to create .DirIcon
rsvg-convert -w 256 -h 256 \
  "$APP_DIR/usr/share/icons/hicolor/scalable/apps/$APP_ID.svg" \
  -o "$APP_DIR/$APP_ID.png"

# downloading appimagetool if necessary
mkdir -p "$TOOL_DIR"
if [ ! -f "$APPIMAGETOOL" ]; then
  curl -L --fail -o "$APPIMAGETOOL" \
    "$URL/appimagetool-$ARCH.AppImage"
fi
chmod +x "$APPIMAGETOOL"

export APPIMAGE_EXTRACT_AND_RUN=1
# the AppDir has no ELF binaries, appimagetool cannot guess the arch itself
export ARCH

"$APPIMAGETOOL" "$APP_DIR" "$OUTPUT"

# clean
rm -rf "$BUILD_DIR"

echo "Built: $OUTPUT"
