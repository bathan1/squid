#!/usr/bin/env sh
set -eu

repo="bathan1/squid"
bin="squid"
install_dir="${INSTALL_DIR:-$HOME/.local/bin}"
version="${SQUID_VERSION:-latest}"

os="$(uname -s | tr '[:upper:]' '[:lower:]')"
arch="$(uname -m)"

case "$os" in
  linux) target_os="unknown-linux-gnu" ;;
  darwin) target_os="apple-darwin" ;;
  *)
    echo "unsupported OS: $os" >&2
    exit 1
    ;;
esac

case "$arch" in
  x86_64|amd64) target_arch="x86_64" ;;
  arm64|aarch64) target_arch="aarch64" ;;
  *)
    echo "unsupported architecture: $arch" >&2
    exit 1
    ;;
esac

target="${target_arch}-${target_os}"
asset="${bin}-${target}.tar.gz"

if [ "$version" = "latest" ]; then
  url="https://github.com/${repo}/releases/latest/download/${asset}"
else
  url="https://github.com/${repo}/releases/download/${version}/${asset}"
fi

tmpdir="$(mktemp -d)"
cleanup() {
  rm -rf "$tmpdir"
}
trap cleanup EXIT INT TERM

mkdir -p "$install_dir"

echo "Downloading ${url}" >&2
if command -v curl >/dev/null 2>&1; then
  curl --fail --location --silent --show-error "$url" -o "$tmpdir/$asset"
elif command -v wget >/dev/null 2>&1; then
  wget -q "$url" -O "$tmpdir/$asset"
else
  echo "curl or wget is required" >&2
  exit 1
fi

tar -xzf "$tmpdir/$asset" -C "$tmpdir"
install "$tmpdir/$bin" "$install_dir/$bin"

echo "Installed ${bin} to ${install_dir}/${bin}" >&2
