#!/bin/sh
# Installs BuildShip on a Mac:
#
#   curl -fsSL https://raw.githubusercontent.com/buildship-ai/vship-plugin/main/install.sh | sh
#
# It puts two things in ~/.buildship and touches nothing else but one line of your shell's startup file:
#   ~/.buildship/bin/buildship   the command, from this repository's GitHub releases
#   ~/.buildship/go              the Go that buildship builds your workflows with (the go.dev release the
#                                BuildShip release names), used by buildship only: your own Go is left alone
# Every download is checked against the SHA-256 in the release's checksums.txt before it is used. Running it
# again upgrades both; a Go that is already the right version is not downloaded again.
#
# Settings, all optional:
#   BUILDSHIP_VERSION=0.2.0       a release other than the newest
#   BUILDSHIP_HOME=dir            install somewhere other than ~/.buildship
#   BUILDSHIP_NO_MODIFY_PATH=1    do not add ~/.buildship/bin to the PATH in your shell's startup file
#   BUILDSHIP_DOWNLOAD_URL=url    take the release from here (a folder made by scripts/release.sh, for testing)
#   BUILDSHIP_GO_URL=url          take Go from here instead of https://dl.google.com/go
#
# The beta runs on macOS only: Linux and Windows are not supported yet.

set -eu

# Everything is inside main, called on the last line, so a download cut short runs nothing.
main() {
  repo="buildship-ai/vship-plugin"
  home="${BUILDSHIP_HOME:-$HOME/.buildship}"
  version="${BUILDSHIP_VERSION:-}"
  version="${version#v}"

  if [ -n "${BUILDSHIP_DOWNLOAD_URL:-}" ]; then
    base="${BUILDSHIP_DOWNLOAD_URL%/}"
    proto="=https,http,file"
  elif [ -n "$version" ]; then
    base="https://github.com/$repo/releases/download/v$version"
    proto="=https"
  else
    base="https://github.com/$repo/releases/latest/download"
    proto="=https"
  fi
  go_base="${BUILDSHIP_GO_URL:-https://dl.google.com/go}"
  go_base="${go_base%/}"
  if [ -n "${BUILDSHIP_GO_URL:-}" ]; then
    proto="=https,http,file"
  fi

  case "$(uname -s)" in
    Darwin) ;;
    Linux) fail "BuildShip's beta runs on macOS only. Linux is not supported yet." ;;
    MINGW* | MSYS* | CYGWIN* | Windows*) fail "BuildShip's beta runs on macOS only. Windows is not supported yet." ;;
    *) fail "BuildShip's beta runs on macOS only, and this is $(uname -s)." ;;
  esac
  case "$(uname -m)" in
    arm64) arch=arm64 ;;
    x86_64)
      arch=amd64
      # a terminal running under Rosetta says x86_64 on Apple silicon: install the native build
      if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = "1" ]; then
        arch=arm64
      fi
      ;;
    *) fail "BuildShip runs on Apple silicon and Intel Macs, and this one is $(uname -m)." ;;
  esac
  for tool in curl tar shasum mktemp; do
    command -v "$tool" >/dev/null 2>&1 || fail "The installer needs $tool, which this Mac does not have."
  done

  tmp=$(mktemp -d "${TMPDIR:-/tmp}/buildship-install.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 1' INT TERM

  say "Downloading BuildShip${version:+ $version} for macOS ($arch)"
  fetch "$base/checksums.txt" "$tmp/checksums.txt" quiet ||
    fail "Could not download the release's checksums.txt from $base."

  cli="buildship-darwin-$arch.tar.gz"
  fetch "$base/$cli" "$tmp/$cli" quiet || fail "Could not download $cli from $base."
  verify "$tmp" "$cli"
  mkdir -p "$tmp/cli"
  tar -xzf "$tmp/$cli" -C "$tmp/cli"
  [ -f "$tmp/cli/buildship" ] || fail "$cli does not hold the buildship command."

  # the release names the Go it was made for: a line "<sha256>  go1.27.4.darwin-arm64.tar.gz" of checksums.txt
  go_file=$(awk -v a="$arch" '$2 ~ ("^go[0-9][0-9a-z.]*\\.darwin-" a "\\.tar\\.gz$") { print $2; exit }' "$tmp/checksums.txt")
  [ -n "$go_file" ] || fail "The release does not say which Go to install (no go…darwin-$arch.tar.gz in checksums.txt)."
  go_version="${go_file%.darwin-*}"
  have=""
  if [ -f "$home/go/VERSION" ]; then
    have=$(head -n 1 "$home/go/VERSION")
  fi
  if [ "$have" = "$go_version" ] && [ -x "$home/go/bin/go" ]; then
    say "Go ${go_version#go} is already in $(show "$home/go")"
  else
    say "Downloading Go ${go_version#go} (about 60 MB) for $(show "$home/go")"
    fetch "$go_base/$go_file" "$tmp/$go_file" progress || fail "Could not download $go_file from $go_base."
    verify "$tmp" "$go_file"
    mkdir -p "$home"
    rm -rf "$home/go.new" "$home/go.old"
    mkdir -p "$home/go.new"
    tar -xzf "$tmp/$go_file" -C "$home/go.new"
    [ -x "$home/go.new/go/bin/go" ] || fail "$go_file does not hold a go command."
    if [ -d "$home/go" ]; then
      mv "$home/go" "$home/go.old"
    fi
    mv "$home/go.new/go" "$home/go"
    rm -rf "$home/go.new" "$home/go.old"
  fi

  mkdir -p "$home/bin"
  cp "$tmp/cli/buildship" "$home/bin/buildship.new"
  chmod 755 "$home/bin/buildship.new"
  # a rename, so a buildship that is running keeps its file and the next one started is the new one
  mv -f "$home/bin/buildship.new" "$home/bin/buildship"
  installed=$("$home/bin/buildship" version 2>/dev/null) || fail "The buildship command that was downloaded does not run on this Mac."

  path_note=$(add_to_path "$home/bin")

  say ""
  say "$installed is installed: $(show "$home/bin/buildship"), with Go ${go_version#go} in $(show "$home/go")."
  if [ -n "$path_note" ]; then
    say "$path_note"
  fi
  case ":$PATH:" in
    *":$home/bin:"*) ;;
    *) say "Open a new terminal to use it, or run this in this one:  export PATH=\"$(as_var "$home/bin"):\$PATH\"" ;;
  esac
  say ""
  say "Start a project:  buildship init my-app && cd my-app && buildship dev"
}

# add_to_path adds the folder to the PATH in the startup file of the user's shell, once, and prints what it did.
add_to_path() {
  dir="$1"
  if [ -n "${BUILDSHIP_NO_MODIFY_PATH:-}" ]; then
    echo "Your PATH was left alone (BUILDSHIP_NO_MODIFY_PATH): add $(show "$dir") to it yourself."
    return
  fi
  # $HOME stays a variable in the line, so the file reads the way people write it
  shown_dir=$(as_var "$dir")
  case "$(basename "${SHELL:-}")" in
    zsh)
      rc="${ZDOTDIR:-$HOME}/.zshrc"
      line="export PATH=\"$shown_dir:\$PATH\""
      ;;
    bash)
      rc="$HOME/.bash_profile"
      line="export PATH=\"$shown_dir:\$PATH\""
      ;;
    fish)
      rc="$HOME/.config/fish/conf.d/buildship.fish"
      line="fish_add_path \"$shown_dir\""
      ;;
    *)
      echo "Add $(show "$dir") to your PATH: this installer does not know your shell (${SHELL:-none})."
      return
      ;;
  esac
  if [ -f "$rc" ] && grep -qF "$line" "$rc"; then
    return
  fi
  mkdir -p "$(dirname "$rc")"
  printf '\n# BuildShip\n%s\n' "$line" >> "$rc"
  echo "Added $(show "$dir") to your PATH in $(show "$rc")."
}

# fetch downloads a URL to a file; "progress" shows a bar when someone is watching.
fetch() {
  if [ "$3" = progress ] && [ -t 2 ]; then
    curl --proto "$proto" -fL --progress-bar -o "$2" "$1"
  else
    curl --proto "$proto" -fsSL -o "$2" "$1"
  fi
}

# verify checks a downloaded file against its line in checksums.txt, and stops the install when they differ.
verify() {
  want=$(awk -v f="$2" '$2 == f { print $1; exit }' "$1/checksums.txt")
  [ -n "$want" ] || fail "checksums.txt has no line for $2, so it cannot be checked."
  got=$(shasum -a 256 "$1/$2" | awk '{ print $1 }')
  [ "$want" = "$got" ] || fail "$2 is not the file the release names (its SHA-256 is $got, not $want). Nothing was installed from it."
}

# show writes a path under the home folder with ~, as people read it.
show() {
  case "$1" in
    "$HOME"/*) echo "~/${1#"$HOME"/}" ;;
    *) echo "$1" ;;
  esac
}

# as_var writes a path under the home folder with $HOME, for a line of shell that is to be run or kept.
as_var() {
  case "$1" in
    "$HOME"/*) echo "\$HOME/${1#"$HOME"/}" ;;
    *) echo "$1" ;;
  esac
}

say() { printf '%s\n' "$1"; }
fail() {
  printf 'buildship install: %s\n' "$1" >&2
  exit 1
}

main "$@"
