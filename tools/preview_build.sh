#!/usr/bin/env bash
# A phone preview beside the tester version: its own app ID, no services, no purchases and slow frames in the log.
# It is debuggable, so a test save can be put in with `adb shell run-as`.
# Run: STITCHFALL_KEY=<throwaway keystore outside the repo> tools/preview_build.sh <version code> <out.apk>
# Needs Godot's export templates, an Android SDK set in the editor settings, and a key with the alias and password "preview".
set -euo pipefail
code="$1"
out="$(realpath -m "$2")"
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
(cd "$root" && git ls-files -z | tar --null --ignore-failed-read -T - -cf - 2>/dev/null) | tar -xf - -C "$work"
[ -d "$root/.godot" ] && cp -r "$root/.godot" "$work/.godot"
cd "$work"
rm -rf addons google-services.json android
version="$(sed -n 's/^## \([0-9.]*\).*/\1/p' CHANGELOG.md | head -1)"
python3 - "$code" "$version" <<'PY'
import re, sys
code, version = sys.argv[1:]
text = open("export_presets.cfg").read()
start = text.index("[preset.2]")
head, apk = text[:start], text[start:]
for key, value in {
    "gradle_build/use_gradle_build": "false", "gradle_build/compress_native_libraries": "false", "gradle_build/export_format": "0", "gradle_build/min_sdk": '""', "gradle_build/target_sdk": '""',
    "version/code": code, "version/name": '"%s-preview"' % version, "package/unique_name": '"studio.chaosmos.preview.stitchfall"',
    "package/name": '"Stitchfall preview"', "architectures/armeabi-v7a": "false", "permissions/internet": "false",
}.items():
    apk, found = re.subn(r"(?m)^%s=.*$" % re.escape(key), lambda _m: "%s=%s" % (key, value), apk)
    if not found:
        apk += "%s=%s\n" % (key, value)
apk = re.sub(r"(?m)^(plugins/|firebase/|play_)\S*=true$", lambda m: m.group(0).replace("=true", "=false"), apk)
open("export_presets.cfg", "w").write(head + apk)
project = open("project.godot").read()
project = re.sub(r"(?ms)^\[editor_plugins\].*?(?=^\[)", "", project)
# The game has no autoloads of its own, so the section is added here.
assert "[autoload]" not in project
project += '\n[autoload]\n\nSlow="*res://preview_slow.gd"\n'
open("project.godot", "w").write(project)
PY
cp tools/preview_slow.gd preview_slow.gd
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$STITCHFALL_KEY" GODOT_ANDROID_KEYSTORE_DEBUG_USER=preview GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=preview
mkdir -p "$(dirname "$out")"
godot --headless --import > "$work/import.log" 2>&1 || true
godot --headless --export-debug "Android APK" "$out" 2>&1 | grep -vE "^\[|^$|savepack|WARNING" | tail -20
ls -l "$out"
