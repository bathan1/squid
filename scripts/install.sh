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

download() {
  url="$1"
  output="$2"

  if command -v curl >/dev/null 2>&1; then
    curl --fail --location --silent --show-error "$url" -o "$output"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$url" -O "$output"
  else
    echo "curl or wget is required" >&2
    exit 1
  fi
}

download_stdout() {
  url="$1"

  if command -v curl >/dev/null 2>&1; then
    curl --fail --location --silent --show-error "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$url" -O -
  else
    echo "curl or wget is required" >&2
    exit 1
  fi
}

if [ "$version" = "latest" ]; then
  api_url="https://api.github.com/repos/${repo}/releases"
  echo "Resolving latest release from ${api_url}" >&2
  version="$(
    download_stdout "$api_url" \
      | tr '{,' '\n\n' \
      | sed -n 's/^[[:space:]]*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' \
      | sed -n '1p'
  )"

  if [ -z "$version" ]; then
    echo "could not resolve latest release for ${repo}" >&2
    exit 1
  fi
fi

url="https://github.com/${repo}/releases/download/${version}/${asset}"

tmpdir="$(mktemp -d)"
cleanup() {
  rm -rf "$tmpdir"
}
trap cleanup EXIT INT TERM

mkdir -p "$install_dir"

echo "Downloading ${url}" >&2
download "$url" "$tmpdir/$asset"

tar -xzf "$tmpdir/$asset" -C "$tmpdir"
install "$tmpdir/$bin" "$install_dir/$bin"

echo "Installed ${bin} to ${install_dir}/${bin}" >&2
