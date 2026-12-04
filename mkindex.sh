#!/usr/bin/env bash
# 重新生成 Sileo/APT 源索引（新增或删除 debs/ 里的 deb 之后跑一次）
set -e
cd "$(dirname "$0")"
: > Packages
for f in debs/*.deb; do
  [ -e "$f" ] || continue
  b=$(basename "$f")
  {
    dpkg-deb -f "$f"
    printf 'Filename: %s\n' "debs/$b"
    printf 'Size: %s\n' "$(stat -c%s "$f")"
    printf 'MD5sum: %s\n' "$(md5sum "$f" | cut -d' ' -f1)"
    printf 'SHA1: %s\n' "$(sha1sum "$f" | cut -d' ' -f1)"
    printf 'SHA256: %s\n' "$(sha256sum "$f" | cut -d' ' -f1)"
    printf '\n'
  } >> Packages
done
gzip -9 -n -k -f Packages
printf 'Origin: srl06's Repo\nLabel: srl06\nSuite: stable\nCodename: ios\nVersion: 1.0\nArchitectures: iphoneos-arm64 iphoneos-arm64e\nComponents: main\nDescription: srl06‘s Repo - iOS jailbreak APT repository\n' > Release
echo "OK: $(grep -c '^Package: ' Packages) 个包已写入 Packages / Packages.gz / Release"
