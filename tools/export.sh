#!/bin/bash
# Builds release zips for Windows, macOS and Linux into builds/, ready to
# upload to itch.io.
#
#   tools/export.sh            every platform
#   tools/export.sh macos      one of: windows, macos, linux
#
# builds/ holds this version's zips and nothing else: zips from any other
# version are moved to builds/old/ first, so what is at the top is what
# goes to itch.
#
# The project is copied to a temporary folder first and exported from the
# copy, with the development tooling left out: the Godot AI editor plugin
# and its autoload, the tests, the Blender tools and the docs. The working
# project is never changed. It needs Godot's export templates installed
# (Editor > Manage Export Templates) for the same version as the editor.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-$HOME/Downloads/Godot.app/Contents/MacOS/Godot}"
ONLY="${1:-all}"
VERSION="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$ROOT/project.godot")"
NAME="dont-get-cancelled-${VERSION:-dev}"
OUT="$ROOT/builds"
WORK="$(mktemp -d)"
SRC="$WORK/src"
trap 'rm -rf "$WORK"' EXIT

echo "Exporting $NAME from a clean copy of the project..."
mkdir -p "$SRC" "$OUT"

# Earlier versions' zips step aside.
for old in "$OUT"/dont-get-cancelled-*.zip; do
	[ -e "$old" ] || continue
	case "$(basename "$old")" in
		"$NAME"-*) ;;
		*)
			mkdir -p "$OUT/old"
			mv "$old" "$OUT/old/"
			echo "Moved $(basename "$old") to builds/old/"
			;;
	esac
done
rsync -a \
	--exclude '.git' --exclude '.godot' --exclude 'builds' --exclude '.claude' --exclude '.mcp.json' \
	--exclude 'addons' --exclude 'tests' --exclude 'tools' --exclude 'docs' --exclude '*.md' \
	"$ROOT/" "$SRC/"

# The copy's project file: no editor plugin, no helper autoload, and the
# texture setting a universal (Intel and Apple Silicon) Mac build asks for.
perl -0pi -e 's/^_mcp_game_helper=.*\n//m; s/^\[editor_plugins\]\n\nenabled=.*\n//m; s/^(\[rendering\]\n)/$1\ntextures\/vram_compression\/import_etc2_astc=true/m' "$SRC/project.godot"
if grep -q "godot_ai" "$SRC/project.godot"; then
	echo "The development plugin is still in the copied project file. Stopping." >&2
	exit 1
fi

echo "Importing..."
"$GODOT" --headless --path "$SRC" --import > "$WORK/import.log" 2>&1 || true

export_one() {
	local preset="$1" file="$2"
	mkdir -p "$(dirname "$file")"
	echo "Exporting $preset..."
	if ! "$GODOT" --headless --path "$SRC" --export-release "$preset" "$file" > "$WORK/export.log" 2>&1 || [ ! -e "$file" ]; then
		grep -i "error" "$WORK/export.log" | head -20 >&2 || true
		echo "Exporting $preset failed. The full log: $WORK/export.log (kept)." >&2
		trap - EXIT
		exit 1
	fi
}

if [ "$ONLY" = "all" ] || [ "$ONLY" = "windows" ]; then
	export_one "Windows Desktop" "$WORK/windows/DontGetCancelled.exe"
	cp "$ROOT/tools/README-for-players.txt" "$WORK/windows/README.txt"
	rm -f "$OUT/$NAME-windows.zip"
	(cd "$WORK/windows" && zip -q -r "$OUT/$NAME-windows.zip" .)
fi

if [ "$ONLY" = "all" ] || [ "$ONLY" = "macos" ]; then
	# Godot zips the .app itself, which keeps its signature and symlinks.
	export_one "macOS" "$WORK/macos/$NAME-macos.zip"
	cp "$WORK/macos/$NAME-macos.zip" "$OUT/$NAME-macos.zip"
fi

if [ "$ONLY" = "all" ] || [ "$ONLY" = "linux" ]; then
	export_one "Linux" "$WORK/linux/DontGetCancelled.x86_64"
	chmod +x "$WORK/linux/DontGetCancelled.x86_64"
	cp "$ROOT/tools/README-for-players.txt" "$WORK/linux/README.txt"
	rm -f "$OUT/$NAME-linux.zip"
	(cd "$WORK/linux" && zip -q -r "$OUT/$NAME-linux.zip" .)
fi

cp "$ROOT/tools/README-for-players.txt" "$OUT/README.txt"
echo "Done. To upload:"
ls -lh "$OUT" | grep -v "^total" | grep -v " old$"
