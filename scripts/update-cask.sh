#!/bin/sh
# Points the Homebrew cask at the version just released. Needs GH_TOKEN with write access to the tap.
set -eu
cd "$(dirname "$0")/.."

VERSION=$(cat VERSION)
SHA=$(cut -d' ' -f1 "dist/CloseQuits-$VERSION.zip.sha256")
TAP=$(mktemp -d)

gh repo clone swpknl/homebrew-tap "$TAP" -- --quiet --depth 1
CASK="$TAP/Casks/closequits.rb"
sed -e "s/^  version \".*\"/  version \"$VERSION\"/" \
    -e "s/^  sha256 \".*\"/  sha256 \"$SHA\"/" "$CASK" > "$CASK.new"
mv "$CASK.new" "$CASK"

# Fail loudly if the cask's layout changed and the edit didn't apply.
grep -q "version \"$VERSION\"" "$CASK"
grep -q "sha256 \"$SHA\"" "$CASK"

if git -C "$TAP" diff --quiet; then
    echo "Cask already at $VERSION"
    exit 0
fi
git -C "$TAP" -c user.name="github-actions[bot]" \
    -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
    commit -qam "Update CloseQuits to $VERSION"
git -C "$TAP" -c credential.helper= -c credential.helper='!gh auth git-credential' push -q
echo "Cask updated to $VERSION"
