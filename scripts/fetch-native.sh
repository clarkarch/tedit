#!/bin/sh
# Fetch the native OpenTUI artifacts for one platform into one directory.
#
# Usage: sh scripts/fetch-native.sh <platform> [directory]
#
#   <platform>   x86_64-linux, aarch64-linux, x86_64-linux-musl, aarch64-linux-musl,
#                x86_64-macos, aarch64-macos, x86_64-windows, aarch64-windows
#   <directory>  where to put them (default: a fresh temp directory)
#
# The directory is printed, so `export OPENTUI_LIB_DIR=$(sh scripts/fetch-native.sh ...)`
# works. Linux hosts need nothing: the fork commits those artifacts.
#
# The fork's own script reads per-asset digests from `gh release view`, which older gh
# versions leave empty. This one checks every file against native-artifacts.json instead.
set -eu

target=$1
dir=${2:-}

case "$target" in
    *-linux | *-linux-musl) shared=libopentui.so ;;
    *-macos) shared=libopentui.dylib ;;
    *-windows) shared=opentui.dll ;;
    *) usage() { echo "usage: sh $0 <platform> [directory]" >&2; exit 2; }; usage ;;
esac

case "$target" in
    *-windows) files="opentui.h $shared opentui.lib" ;;
    *) files="opentui.h $shared libopentui.a" ;;
esac

if [ -z "$dir" ]; then
    dir=$(mktemp -d)
else
    mkdir -p "$dir"
fi
dir=$(CDPATH='' cd -- "$dir" && pwd)
# gh and rustc on Windows need Windows paths, not MSYS ones.
if command -v cygpath >/dev/null 2>&1; then
    native_dir=$(cygpath -w "$dir")
else
    native_dir=$dir
fi

python=$(command -v python3 || command -v python)
repo=clarkarch/opentui-fork
release=native-latest

gh release download "$release" --repo "$repo" --pattern native-artifacts.json --dir "$native_dir" --clobber

for file in $files; do
    asset="native-$target-$file"
    expected=$("$python" - "$dir/native-artifacts.json" "$target" "$file" <<'PY'
import json
import sys

manifest, target, file = sys.argv[1:4]
entry = json.load(open(manifest))["artifacts"][target]
if file == entry["file"]:
    print(entry["sha256"])
else:
    print(entry["files"][file]["sha256"])
PY
)

    gh release download "$release" --repo "$repo" --pattern "$asset" --dir "$native_dir" --clobber

    if command -v sha256sum >/dev/null 2>&1; then
        actual=$(sha256sum "$dir/$asset" | cut -d' ' -f1)
    else
        actual=$(shasum -a 256 "$dir/$asset" | cut -d' ' -f1)
    fi
    if [ "$actual" != "$expected" ]; then
        echo "error: $asset does not match the release manifest" >&2
        exit 1
    fi

    mv "$dir/$asset" "$dir/$file"
done

rm -f "$dir/native-artifacts.json"
echo "$native_dir"