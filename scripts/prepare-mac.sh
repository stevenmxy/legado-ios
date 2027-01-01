#!/bin/sh
# Open the personal project, or check an unsigned iOS device build.
set -eu

usage() {
    echo "用法: sh scripts/prepare-mac.sh [--team TEAM_ID] [--check]"
}

check=no
team=
while [ "$#" -gt 0 ]; do
    case "$1" in
        --check) check=yes ;;
        --team)
            [ "$#" -ge 2 ] || { usage >&2; exit 2; }
            team=$2
            case "$team" in
                *[!A-Z0-9]*|'') usage >&2; exit 2 ;;
            esac
            [ "${#team}" -eq 10 ] || { echo "Team ID 应为 10 位大写字母或数字。" >&2; exit 2; }
            shift ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
    shift
done

cd "$(dirname "$0")/.."
project=Legado.xcodeproj
if [ "$(uname -s)" != Darwin ]; then
    echo "请在装有 Xcode 的 Mac 上运行。" >&2
    exit 1
fi

# Avoid changing the system-wide xcode-select setting on machines with multiple Xcodes.
if [ -z "${DEVELOPER_DIR:-}" ]; then
    DEVELOPER_DIR=$(xcode-select -p 2>/dev/null || true)
    if [ ! -x "$DEVELOPER_DIR/usr/bin/xcodebuild" ]; then
        DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
    fi
fi
case "$DEVELOPER_DIR" in *.app) DEVELOPER_DIR="$DEVELOPER_DIR/Contents/Developer" ;; esac
export DEVELOPER_DIR
if [ ! -x "$DEVELOPER_DIR/usr/bin/xcodebuild" ]; then
    echo "请先安装并打开完整版 Xcode，完成组件安装。" >&2
    exit 1
fi
xcodebuild -version
sdk=$(xcrun --sdk iphoneos --show-sdk-version)
echo "iOS SDK $sdk"
if ! echo "$sdk" | awk -F. '{exit !($1+0 > 27 || ($1+0 == 27 && $2+0 >= 1))}'; then
    echo "提示：请用 iOS 27.1 或更高版本的 SDK 编译以支持 Duo 折痕检测。" >&2
fi
plutil -lint "$project/project.pbxproj" App/Info.plist App/LegadoCloud.entitlements
python3 -c 'import plistlib' || { echo "项目构建脚本需要 Python 3。" >&2; exit 1; }

if [ -n "$team" ]; then
    local_file=Signing.local.xcconfig
    if [ -e "$local_file" ] || [ -L "$local_file" ]; then
        echo "已存在 $local_file。为保留本地配置，请直接编辑该文件，或去掉 --team。" >&2
        exit 1
    fi
    (umask 077; set -C; printf 'DEVELOPMENT_TEAM = %s\n' "$team" > "$local_file")
    echo "已将 Team ID 写入本机配置。"
fi

if [ "$check" = yes ]; then
    output="$PWD/DerivedData/PersonalCheck"
    xcodebuild -project "$project" -scheme Legado -configuration Release \
        -destination 'generic/platform=iOS' -derivedDataPath "$output" \
        CODE_SIGNING_ALLOWED=NO build
    python3 - "$output/Build/Products/Release-iphoneos/Legado.app/Info.plist" <<'PY'
import plistlib
import sys

with open(sys.argv[1], "rb") as file:
    info = plistlib.load(file)
bundle = info["CFBundleIdentifier"]
if not bundle or "$(" in bundle or bundle == "com.epiboly.legado":
    sys.exit("个人版 Bundle ID 未正确生效。")
if not {1, 2}.issubset(info.get("UIDeviceFamily", [])):
    sys.exit("构建产物需要同时支持 iPhone 和 iPad。")
print(f"未签名的 iOS 构建已通过检查，支持 iPhone 和 iPad。Bundle ID 为 {bundle}。")
PY
else
    echo "在 Xcode 选择 Legado → Signing & Capabilities → Team，然后选择真机并按 ⌘R。"
    open -a "${DEVELOPER_DIR%/Contents/Developer}" "$project"
fi
