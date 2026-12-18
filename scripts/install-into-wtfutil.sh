#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
WTFUTIL_DIR="${1:-/Users/leonid/src/wtfutil}"

if [[ ! -d "$WTFUTIL_DIR" ]]; then
  echo "Error: wtfutil directory not found at $WTFUTIL_DIR" >&2
  exit 1
fi

echo "Syncing modules/noteking -> $WTFUTIL_DIR/modules/noteking"
mkdir -p "$WTFUTIL_DIR/modules/noteking"
cp "$REPO_DIR/modules/noteking/"*.go "$WTFUTIL_DIR/modules/noteking/"

# Strip standalone-repo build tags so wtfutil compiles settings.go and widget.go
for f in "$WTFUTIL_DIR/modules/noteking/"*.go; do
  sed -i '' '/^\/\/go:build wtfutil$/d' "$f"
done

if ! grep -q '"github.com/wtfutil/wtf/modules/noteking"' "$WTFUTIL_DIR/app/widget_maker.go"; then
  echo "Warning: noteking is not yet registered in $WTFUTIL_DIR/app/widget_maker.go" >&2
  exit 1
fi

echo "Running tests in $WTFUTIL_DIR/modules/noteking..."
(cd "$WTFUTIL_DIR" && go test ./modules/noteking/...)

echo "Installing wtfutil from $WTFUTIL_DIR..."
GOBIN="${GOBIN:-$(go env GOPATH)/bin}"
mkdir -p "$GOBIN"
(cd "$WTFUTIL_DIR" && GOBIN="$GOBIN" go install -ldflags="-s -w" .)
echo "Installed to $GOBIN/wtf"
