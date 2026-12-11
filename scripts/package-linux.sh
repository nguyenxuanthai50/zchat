#!/usr/bin/env bash
set -euo pipefail

# Build Linux release packages (.rpm, .deb, .AppImage) for ZChat into dist/
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(awk -F'"' '/^version *=/{print $2; exit}' Cargo.toml)"
ARCH="$(uname -m)"
DEB_ARCH="amd64"
[[ "$ARCH" == "aarch64" ]] && DEB_ARCH="arm64"
DIST_DIR="$ROOT_DIR/dist"
mkdir -p "$DIST_DIR"

FORMATS="${*:-rpm deb appimage}"

echo "[zchat-pkg] Building release binary (v${VERSION}, ${ARCH})..."
cargo build --release --bin zchat
BIN="$ROOT_DIR/target/release/zchat"

build_deb() {
  echo "[zchat-pkg] Packaging .deb (${DEB_ARCH})..."
  if command -v cargo-deb >/dev/null 2>&1; then
    cargo deb --no-build --output "$DIST_DIR/zchat_${VERSION}_${DEB_ARCH}.deb"
  elif command -v dpkg-deb >/dev/null 2>&1; then
    local stage="$DIST_DIR/.stage-deb"
    rm -rf "$stage"
    mkdir -p "$stage/DEBIAN" \
      "$stage/usr/bin" \
      "$stage/usr/share/applications" \
      "$stage/usr/share/metainfo" \
      "$stage/usr/share/icons/hicolor/256x256/apps"
    install -Dm755 "$BIN" "$stage/usr/bin/zchat"
    install -Dm644 packaging/linux/zchat.desktop "$stage/usr/share/applications/zchat.desktop"
    install -Dm644 packaging/linux/io.zchat.ZChat.metainfo.xml "$stage/usr/share/metainfo/io.zchat.ZChat.metainfo.xml"
    install -Dm644 assets/zchat.png "$stage/usr/share/icons/hicolor/256x256/apps/zchat.png"
    cat > "$stage/DEBIAN/control" <<EOF
Package: zchat
Version: ${VERSION}
Section: net
Priority: optional
Architecture: ${DEB_ARCH}
Maintainer: ZChat Contributors
Depends: libvulkan1, libwayland-client0, libxkbcommon0
Recommends: ffmpeg
Description: Native GPU-accelerated Rust desktop client for Zalo (GPUI)
EOF
    dpkg-deb --build --root-owner-group "$stage" "$DIST_DIR/zchat_${VERSION}_${DEB_ARCH}.deb"
    rm -rf "$stage"
  else
    echo "[zchat-pkg] SKIP .deb: install cargo-deb or dpkg-deb"
  fi
}

build_rpm() {
  echo "[zchat-pkg] Packaging .rpm (${ARCH})..."
  if command -v cargo-generate-rpm >/dev/null 2>&1; then
    cargo generate-rpm --output "$DIST_DIR"
  elif command -v rpmbuild >/dev/null 2>&1; then
    local top="$DIST_DIR/.rpmbuild"
    rm -rf "$top"
    mkdir -p "$top"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
    cat > "$top/SPECS/zchat.spec" <<EOF
Name:           zchat
Version:        ${VERSION}
Release:        1%{?dist}
Summary:        Lightweight native Rust desktop client for Zalo
License:        GPL-3.0-only
Requires:       vulkan-loader, libxkbcommon
Recommends:     ffmpeg-free
%global debug_package %{nil}

%description
ZChat is a native GPU-accelerated Rust desktop client for Zalo built with GPUI.

%install
install -Dm755 "$BIN" %{buildroot}/usr/bin/zchat
install -Dm644 "$ROOT_DIR/packaging/linux/zchat.desktop" %{buildroot}/usr/share/applications/zchat.desktop
install -Dm644 "$ROOT_DIR/packaging/linux/io.zchat.ZChat.metainfo.xml" %{buildroot}/usr/share/metainfo/io.zchat.ZChat.metainfo.xml
install -Dm644 "$ROOT_DIR/assets/zchat.png" %{buildroot}/usr/share/icons/hicolor/256x256/apps/zchat.png

%files
/usr/bin/zchat
/usr/share/applications/zchat.desktop
/usr/share/metainfo/io.zchat.ZChat.metainfo.xml
/usr/share/icons/hicolor/256x256/apps/zchat.png
EOF
    rpmbuild --define "_topdir $top" -bb "$top/SPECS/zchat.spec"
    find "$top/RPMS" -name '*.rpm' -exec cp -f {} "$DIST_DIR/" \;
    rm -rf "$top"
  else
    echo "[zchat-pkg] SKIP .rpm: install cargo-generate-rpm or rpm-build"
  fi
}

build_appimage() {
  echo "[zchat-pkg] Packaging .AppImage (${ARCH})..."
  local appdir="$DIST_DIR/ZChat.AppDir"
  rm -rf "$appdir"
  mkdir -p "$appdir/usr/bin" \
    "$appdir/usr/share/applications" \
    "$appdir/usr/share/metainfo" \
    "$appdir/usr/share/icons/hicolor/256x256/apps"
  install -Dm755 "$BIN" "$appdir/usr/bin/zchat"
  install -Dm644 packaging/linux/zchat.desktop "$appdir/zchat.desktop"
  install -Dm644 packaging/linux/zchat.desktop "$appdir/usr/share/applications/zchat.desktop"
  install -Dm644 packaging/linux/io.zchat.ZChat.metainfo.xml "$appdir/usr/share/metainfo/io.zchat.ZChat.metainfo.xml"
  install -Dm644 assets/zchat.png "$appdir/zchat.png"
  install -Dm644 assets/zchat.png "$appdir/usr/share/icons/hicolor/256x256/apps/zchat.png"
  cat > "$appdir/AppRun" <<'EOF'
#!/usr/bin/env bash
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/zchat" "$@"
EOF
  chmod +x "$appdir/AppRun"

  if command -v appimagetool >/dev/null 2>&1; then
    ARCH="$ARCH" appimagetool "$appdir" "$DIST_DIR/ZChat-${VERSION}-${ARCH}.AppImage"
    rm -rf "$appdir"
  else
    echo "[zchat-pkg] AppDir staged at $appdir (install appimagetool to finalize .AppImage)"
  fi
}

for fmt in $FORMATS; do
  case "$fmt" in
    deb) build_deb ;;
    rpm) build_rpm ;;
    appimage) build_appimage ;;
    *) echo "[zchat-pkg] Unknown format: $fmt" >&2; exit 1 ;;
  esac
done

echo "[zchat-pkg] Output artifacts in $DIST_DIR:"
ls -lh "$DIST_DIR"
