#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IOSEVKA_TAG="v34.4.0"
IOSEVKA_DIR="$ROOT/.cache/iosevka"
DIST_DIR="$ROOT/dist"
JOBS="${JOBS:-$(nproc)}"
PLAN="${PLAN:-ThreeLinesMono}"

ensure_iosevka() {
  if [ ! -d "$IOSEVKA_DIR/.git" ]; then
    mkdir -p "$ROOT/.cache"
    git clone --depth 1 --branch "$IOSEVKA_TAG" https://github.com/be5invis/Iosevka.git "$IOSEVKA_DIR"
  fi
  if [ ! -d "$IOSEVKA_DIR/node_modules" ]; then
    (cd "$IOSEVKA_DIR" && npm install)
  fi
}

build_plan() {
  local plan="$1"
  local target="ttf-unhinted"
  if command -v ttfautohint >/dev/null 2>&1; then
    target="ttf"
  fi

  ensure_iosevka
  cp "$ROOT/private-build-plans.toml" "$IOSEVKA_DIR/private-build-plans.toml"

  echo "==> Building $plan ($target, jobs=$JOBS)..."
  (cd "$IOSEVKA_DIR" && npm run build -- "${target}::${plan}" "--jCmd=${JOBS}")

  mkdir -p "$DIST_DIR/$plan"
  rm -f "$DIST_DIR/$plan"/*.ttf
  if [ "$target" = "ttf" ]; then
    cp "$IOSEVKA_DIR/dist/$plan/TTF/"*.ttf "$DIST_DIR/$plan/"
  else
    cp "$IOSEVKA_DIR/dist/$plan/TTF-Unhinted/"*.ttf "$DIST_DIR/$plan/"
  fi

  echo "==> Base TTFs ready in $DIST_DIR/$plan:"
  ls -1 "$DIST_DIR/$plan"
}

patch_nerd_fonts() {
  local plan="${1:-$PLAN}"
  local in_dir="$DIST_DIR/$plan"
  local out_dir="$DIST_DIR/${plan}NF"

  if [ ! -d "$in_dir" ] || [ -z "$(ls -A "$in_dir"/*.ttf 2>/dev/null || true)" ]; then
    echo "No built fonts found in $in_dir. Run ./build.sh build first." >&2
    exit 1
  fi

  mkdir -p "$out_dir"
  rm -f "$out_dir"/*.ttf

  echo "==> Patching Nerd Font icons into $plan (Docker nerdfonts/patcher, jobs=$JOBS)..."
  docker run --rm \
    -u "$(id -u):$(id -g)" \
    -e "PN=$JOBS" \
    -v "$in_dir:/in" \
    -v "$out_dir:/out" \
    nerdfonts/patcher --complete --careful --makegroups -1 --no-progressbars

  echo "==> Patched Nerd Font TTFs ready in $out_dir:"
  ls -1 "$out_dir"/*.ttf
}

build_web() {
  ensure_iosevka
  cp "$ROOT/private-build-plans.toml" "$IOSEVKA_DIR/private-build-plans.toml"
  echo "==> Building ThreeLinesMonoWeb (woff2-unhinted, jobs=$JOBS)..."
  (cd "$IOSEVKA_DIR" && npm run build -- "woff2-unhinted::ThreeLinesMonoWeb" "--jCmd=${JOBS}")
  mkdir -p "$DIST_DIR/ThreeLinesMonoWeb"
  rm -f "$DIST_DIR/ThreeLinesMonoWeb"/*.woff2
  cp "$IOSEVKA_DIR/dist/ThreeLinesMonoWeb/WOFF2-Unhinted/"*.woff2 "$DIST_DIR/ThreeLinesMonoWeb/"
  ls -lh "$DIST_DIR/ThreeLinesMonoWeb"
}

install_fonts() {
  local plan="${1:-$PLAN}"
  local src_dir="$DIST_DIR/${plan}NF"
  if [ ! -d "$src_dir" ] || [ -z "$(ls -A "$src_dir"/*.ttf 2>/dev/null || true)" ]; then
    src_dir="$DIST_DIR/$plan"
  fi
  if [ ! -d "$src_dir" ] || [ -z "$(ls -A "$src_dir"/*.ttf 2>/dev/null || true)" ]; then
    echo "No built fonts found. Run ./build.sh first." >&2
    exit 1
  fi

  local target_dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/3LinesMono"
  mkdir -p "$target_dir"
  rm -f "$target_dir"/*.ttf
  cp "$src_dir/"*.ttf "$target_dir/"
  fc-cache -f "$target_dir"
  echo "==> Installed from $src_dir into $target_dir"
  fc-list | grep -i "3 Lines Mono" || true
}

case "${1:-all}" in
  build)
    build_plan "$PLAN"
    ;;
  patch)
    patch_nerd_fonts "$PLAN"
    ;;
  web)
    build_web
    ;;
  all)
    build_plan "$PLAN"
    patch_nerd_fonts "$PLAN"
    ;;
  install)
    install_fonts "$PLAN"
    ;;
  *)
    echo "Usage: $0 [all|build|patch|web|install]"
    echo "  all     Build TTFs + patch Nerd Font icons (default)"
    echo "  build   Build base TTFs only"
    echo "  patch   Patch Nerd Font icons via Docker"
    echo "  web     Build WOFF2 webfont subset"
    echo "  install Install patched TTFs into ~/.local/share/fonts/3LinesMono"
    exit 1
    ;;
esac
