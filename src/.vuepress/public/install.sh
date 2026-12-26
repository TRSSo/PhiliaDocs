#!/bin/sh
# Philia one-click POSIX installer for Linux/macOS
# Usage:
#   curl -fsSL https://p.trss.me/install.sh | sh -s -- [options]
# Options:
#   --source <github|gitee|gitlab|gitcode>   Explicit repository/release host (default: github; NO silent fallback)
#   --mode <ts|rs>                           Runtime mode: TypeScript (Node 24 + pnpm) or Rust binary (default: ts)
#   --dir <path>                             Install directory (default: ./Philia or ./philia-rs)
#   --service <none|user|system>             Optionally generate/enable systemd unit (default: none)
#   --with-webui                             Clone Philia-WebUI into plugin/Philia-WebUI (ts mode)
#   --update                                 Update existing installation in-place from its configured origin
#   -h, --help                               Show this help

set -eu

SOURCE="github"
MODE="ts"
INSTALL_DIR=""
SERVICE="none"
WITH_WEBUI="0"
DO_UPDATE="0"

usage() {
  cat <<'EOF'
Philia installer

Options:
  --source <github|gitee|gitlab|gitcode>   Repository host (default: github; no silent fallback)
  --mode <ts|rs>                           Install mode: ts or rs (default: ts)
  --dir <path>                             Target directory
  --service <none|user|system>             Optional systemd setup (default: none)
  --with-webui                             Also clone Philia-WebUI into plugin/Philia-WebUI (ts mode)
  --update                                 Update existing installation while preserving Project/ and Log/
  -h, --help                               Show help
EOF
}

log() {
  printf '[philia-install] %s\n' "$*"
}

die() {
  printf '[philia-install] ERROR: %s\n' "$*" >&2
  exit 1
}

source_host() {
  case "$1" in
    github) printf 'github.com' ;;
    gitee) printf 'gitee.com' ;;
    gitlab) printf 'gitlab.com' ;;
    gitcode) printf 'gitcode.com' ;;
    *) die "Unsupported --source '$1'. Choose one of: github, gitee, gitlab, gitcode." ;;
  esac
}

detect_rs_asset() {
  os="$(uname -s)"
  arch="$(uname -m)"
  case "${os}:${arch}" in
    Linux:x86_64 | Linux:amd64) printf 'philia-rs-linux-x64' ;;
    Linux:aarch64 | Linux:arm64) printf 'philia-rs-linux-arm64' ;;
    Darwin:arm64 | Darwin:aarch64) printf 'philia-rs-macos-arm64' ;;
    Darwin:x86_64) printf 'philia-rs-macos-x64' ;;
    *) die "Unsupported platform ${os}/${arch} for prebuilt philia-rs binary." ;;
  esac
}

verify_sha512() {
  file="$1"
  sums_file="$2"
  asset_name="$3"
  expected="$(awk -v name="$asset_name" '$2 == name || $2 == "*"name { print $1; exit }' "$sums_file")"
  if [ -z "$expected" ]; then
    die "Checksum entry for '${asset_name}' not found in sha512sums.txt."
  fi
  if command -v sha512sum >/dev/null 2>&1; then
    actual="$(sha512sum "$file" | awk '{ print $1 }')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 512 "$file" | awk '{ print $1 }')"
  else
    die "Neither sha512sum nor shasum is available to verify download integrity."
  fi
  if [ "$expected" != "$actual" ]; then
    die "SHA-512 mismatch for ${asset_name}: expected ${expected}, got ${actual}."
  fi
  log "SHA-512 verified for ${asset_name}."
}

setup_systemd() {
  target_dir="$1"
  mode="$2"
  scope="$3"
  [ "$scope" = "none" ] && return 0
  command -v systemctl >/dev/null 2>&1 || die "systemctl not found; cannot configure --service ${scope}."

  if [ "$mode" = "ts" ]; then
    if [ "$scope" = "system" ]; then
      node "${target_dir}/lib/main.js" service systemd --project "${target_dir}/Project/Impl/Default" --write --out /etc/systemd/system/philia.service
      systemctl daemon-reload
      systemctl enable --now philia
    else
      mkdir -p "${HOME}/.config/systemd/user"
      node "${target_dir}/lib/main.js" service systemd --project "${target_dir}/Project/Impl/Default" --write --out "${HOME}/.config/systemd/user/philia.service"
      systemctl --user daemon-reload
      systemctl --user enable --now philia
    fi
  else
    if [ "$scope" = "system" ]; then
      "${target_dir}/philia-rs" service systemd --root "$target_dir" --dir "${target_dir}/Project/Impl/Default" --name philia-rs --exec "${target_dir}/philia-rs" --write /etc/systemd/system/philia-rs.service
      systemctl daemon-reload
      systemctl enable --now philia-rs
    else
      mkdir -p "${HOME}/.config/systemd/user"
      "${target_dir}/philia-rs" service systemd --root "$target_dir" --dir "${target_dir}/Project/Impl/Default" --name philia-rs --exec "${target_dir}/philia-rs" --write "${HOME}/.config/systemd/user/philia-rs.service"
      systemctl --user daemon-reload
      systemctl --user enable --now philia-rs
    fi
  fi
}

install_ts() {
  host="$1"
  dir="$2"
  command -v git >/dev/null 2>&1 || die "git is required."
  command -v node >/dev/null 2>&1 || die "Node.js v24+ is required."
  command -v pnpm >/dev/null 2>&1 || die "pnpm is required (npm i -g pnpm)."

  if [ "$DO_UPDATE" = "1" ]; then
    [ -d "${dir}/.git" ] || die "No git repository found at '${dir}' for --update."
    log "Updating Philia in ${dir} from configured origin (preserving Project/ and Log/)..."
    old_lock=""
    [ -f "${dir}/pnpm-lock.yaml" ] && old_lock="$(cksum "${dir}/pnpm-lock.yaml")"
    git -C "$dir" pull --ff-only
    new_lock=""
    [ -f "${dir}/pnpm-lock.yaml" ] && new_lock="$(cksum "${dir}/pnpm-lock.yaml")"
    if [ "$old_lock" != "$new_lock" ]; then
      (cd "$dir" && pnpm i -P)
    fi
    if [ -d "${dir}/plugin" ]; then
      for sub in "${dir}/plugin"/*; do
        if [ -d "${sub}/.git" ]; then
          log "Updating plugin $(basename "$sub")..."
          git -C "$sub" pull --ff-only || log "WARN: failed to fast-forward $(basename "$sub"), skipping."
        fi
      done
    fi
    return 0
  fi

  if [ -e "$dir" ]; then
    die "Target directory '${dir}' already exists. Use --update to update an existing install."
  fi

  repo_url="https://${host}/TRSSo/Philia.git"
  log "Cloning ${repo_url} (branch lib) into ${dir}..."
  git clone --depth 1 -b lib "$repo_url" "$dir"
  (cd "$dir" && pnpm i -P)

  if [ "$WITH_WEBUI" = "1" ]; then
    webui_url="https://${host}/TRSSo/Philia-WebUI.git"
    log "Cloning optional ${webui_url} (branch lib) into ${dir}/plugin/Philia-WebUI..."
    mkdir -p "${dir}/plugin"
    if ! git clone --depth 1 -b lib "$webui_url" "${dir}/plugin/Philia-WebUI"; then
      mkdir -p "${dir}/Log"
      printf '%s optional Philia-WebUI clone failed from %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$webui_url" >> "${dir}/Log/install.log"
      log "WARN: optional Philia-WebUI clone failed; recorded in ${dir}/Log/install.log."
    else
      (cd "$dir" && pnpm i -P)
    fi
  fi

  setup_systemd "$dir" "ts" "$SERVICE"
  log "Done. Start with: cd '${dir}' && node . tui"
}

install_rs() {
  host="$1"
  dir="$2"
  command -v curl >/dev/null 2>&1 || die "curl is required."
  asset="$(detect_rs_asset)"
  mkdir -p "$dir"

  if [ "$host" = "gitlab.com" ]; then
    base="https://gitlab.com/TRSSo/philia-rs/-/releases/permalink/latest/downloads"
  else
    base="https://${host}/TRSSo/philia-rs/releases/latest/download"
  fi

  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT

  log "Downloading ${asset} and sha512sums.txt from ${host}..."
  curl -fsSL -o "${tmp_dir}/${asset}" "${base}/${asset}"
  curl -fsSL -o "${tmp_dir}/sha512sums.txt" "${base}/sha512sums.txt"
  verify_sha512 "${tmp_dir}/${asset}" "${tmp_dir}/sha512sums.txt" "$asset"

  mv "${tmp_dir}/${asset}" "${dir}/philia-rs"
  chmod +x "${dir}/philia-rs"
  setup_systemd "$dir" "rs" "$SERVICE"
  log "Done. Start with: '${dir}/philia-rs' tui"
}

main() {
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --source)
        [ "$#" -ge 2 ] || die "--source requires a value."
        SOURCE="$2"
        shift 2
        ;;
      --mode)
        [ "$#" -ge 2 ] || die "--mode requires a value."
        MODE="$2"
        shift 2
        ;;
      --dir)
        [ "$#" -ge 2 ] || die "--dir requires a value."
        INSTALL_DIR="$2"
        shift 2
        ;;
      --service)
        [ "$#" -ge 2 ] || die "--service requires a value."
        SERVICE="$2"
        shift 2
        ;;
      --with-webui)
        WITH_WEBUI="1"
        shift
        ;;
      --update)
        DO_UPDATE="1"
        shift
        ;;
      -h | --help)
        usage
        exit 0
        ;;
      *)
        die "Unknown option: $1"
        ;;
    esac
  done

  host="$(source_host "$SOURCE")"
  case "$SERVICE" in
    none | user | system) ;;
    *) die "Unsupported --service '$SERVICE'. Choose one of: none, user, system." ;;
  esac

  case "$MODE" in
    ts)
      [ -n "$INSTALL_DIR" ] || INSTALL_DIR="./Philia"
      install_ts "$host" "$INSTALL_DIR"
      ;;
    rs)
      [ -n "$INSTALL_DIR" ] || INSTALL_DIR="./philia-rs"
      install_rs "$host" "$INSTALL_DIR"
      ;;
    *)
      die "Unsupported --mode '$MODE'. Choose one of: ts, rs."
      ;;
  esac
}

main "$@"
