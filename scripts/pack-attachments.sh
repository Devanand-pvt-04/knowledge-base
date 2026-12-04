#!/usr/bin/env bash
# Pack ./attachments into <=90MB chunks under ./attachment-chunks (gitignored; transfer out-of-band).
# Usage: scripts/pack-attachments.sh [files|media|all]   (default: files = documents/images/emails, no video)
set -euo pipefail
cd "$(dirname "$0")/.."
scope="${1:-files}"; out=attachment-chunks; rm -rf "$out"; mkdir -p "$out"
case "$scope" in files) dirs=(attachments/files);; media) dirs=(attachments/media);; all) dirs=(attachments/files attachments/media);; *) echo "usage: $0 [files|media|all]" >&2; exit 2;; esac
tar -czf - "${dirs[@]}" attachments-manifest.json | split -b 90m -d -a 3 - "$out/attachments-$scope.tar.gz.part-"
(cd "$out" && shasum -a 256 attachments-"$scope".tar.gz.part-* > "attachments-$scope.sha256")
echo "Wrote $(ls "$out" | wc -l | tr -d ' ') files to $out/"
