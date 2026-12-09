#!/usr/bin/env bash
# Installs the security tools product CI runs (gitleaks, osv-scanner, zizmor)
# for linux amd64 and arm64 into <prefix>/bin and prints that directory.
# Every download must match its pinned sha256, including a cached one.
# Usage: install-security-tools.sh --prefix <absolute-path>
set -euo pipefail

# One pin per line: tool, arch, release URL, sha256 of that file.
# A .tar.gz holds the binary; any other file is the binary itself.
PINS='
gitleaks amd64 https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz 551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
gitleaks arm64 https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_arm64.tar.gz e4a487ee7ccd7d3a7f7ec08657610aa3606637dab924210b3aee62570fb4b080
osv-scanner amd64 https://github.com/google/osv-scanner/releases/download/v2.7.1/osv-scanner_linux_amd64 fb7dab19a8bd9bbe5c3189f09d4b7ee1820c9553a23bac202648a56efd2f6ee8
osv-scanner arm64 https://github.com/google/osv-scanner/releases/download/v2.7.1/osv-scanner_linux_arm64 983d22fbad9724514e3fcc6acc83b5fa64c5ffa6b0d9f510028f22c1b223ff81
zizmor amd64 https://github.com/zizmorcore/zizmor/releases/download/v1.33.1/zizmor-x86_64-unknown-linux-gnu.tar.gz 3e6a301c7a820a2501915f5a9de8c0486da82bdec7965f068477538a98743d43
zizmor arm64 https://github.com/zizmorcore/zizmor/releases/download/v1.33.1/zizmor-aarch64-unknown-linux-gnu.tar.gz aa487c792a7cbbe86e4f8dccd3b66de33b3b51813c090aaa0842d7ea08a3fc35
'

die() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1
}

[[ "$#" -eq 2 && "$1" == --prefix ]] \
  || die 'usage: install-security-tools.sh --prefix <absolute-path>'
prefix=$2
[[ "$prefix" == /?* && "$prefix" != */ ]] \
  || die 'security tools prefix must be an absolute path other than /'
for dir in "$prefix" "$prefix/bin" "$prefix/downloads"; do
  if [[ -e "$dir" || -L "$dir" ]]; then
    [[ -d "$dir" && ! -L "$dir" ]] || die "$dir is not a regular directory"
  fi
done
case "$(uname -m)" in
  x86_64|amd64) arch=amd64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) die "no security tool pins for architecture $(uname -m)" ;;
esac

mkdir -p "$prefix/bin" "$prefix/downloads"
work="$(mktemp -d "$prefix/.work.XXXXXX")"
trap 'rm -rf -- "$work"' EXIT

while read -r tool pin_arch url sum; do
  [[ -n "$tool" && "$pin_arch" == "$arch" ]] || continue
  [[ "$sum" =~ ^[0-9a-f]{64}$ ]] || die "$tool for $arch has no pinned sha256"
  asset="${url##*/}"
  if [[ -n "${ARKIRA_SECURITY_TOOLS_BASE_URL:-}" ]]; then
    url="${ARKIRA_SECURITY_TOOLS_BASE_URL%/}/$asset"
  fi
  rm -f -- "$prefix/bin/$tool"
  cached="$prefix/downloads/$asset"
  if [[ -f "$cached" && ! -L "$cached" && "$(sha256 "$cached")" == "$sum" ]]; then
    printf 'Using verified %s\n' "$asset" >&2
  else
    rm -f -- "$cached"
    curl -fsSL --retry 3 -o "$work/$asset" "$url" || die "could not download $asset"
    actual="$(sha256 "$work/$asset")"
    [[ "$actual" == "$sum" ]] || die "$asset sha256 $actual does not match the pinned $sum"
    mv -- "$work/$asset" "$cached"
    printf 'Downloaded and verified %s\n' "$asset" >&2
  fi
  unpacked="$work/$tool"
  mkdir -p "$unpacked"
  if [[ "$asset" == *.tar.gz ]]; then
    tar -xzf "$cached" -C "$unpacked"
    binary="$(find "$unpacked" -maxdepth 2 -type f -name "$tool" | head -n 1)"
    [[ -n "$binary" ]] || die "$asset does not contain $tool"
  else
    binary="$unpacked/$tool"
    cp -- "$cached" "$binary"
  fi
  chmod 0755 "$binary"
  mv -f -- "$binary" "$prefix/bin/$tool"
done <<< "$PINS"

for tool in gitleaks osv-scanner zizmor; do
  [[ -x "$prefix/bin/$tool" ]] || die "$tool was not installed"
done
if [[ -n "${GITHUB_PATH:-}" ]]; then
  printf '%s\n' "$prefix/bin" >> "$GITHUB_PATH"
fi
printf '%s\n' "$prefix/bin"
