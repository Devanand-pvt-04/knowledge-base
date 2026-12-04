#!/usr/bin/env bash
# Verify and restore chunks produced by pack-attachments.sh into ./attachments.
# Usage: scripts/unpack-attachments.sh <chunk-dir> [files|media|all]
set -euo pipefail
dir="${1:?chunk dir}"; scope="${2:-files}"; root="$(cd "$(dirname "$0")/.." && pwd)"
(cd "$dir" && shasum -a 256 -c "attachments-$scope.sha256")
cat "$dir"/attachments-"$scope".tar.gz.part-* | tar -xzf - -C "$root"
echo "Restored. See attachments-manifest.json for attachment_id -> work item mapping."
