#!/usr/bin/env bash
# Pure-print branch: force Carbon into Pro mode (full menu) and hide the
# Simple/Pro switch in the sidebar. Runs after the Carbon theme is synced.
set -euo pipefail

ZWRT_DIR="${1:?Usage: patch-carbon-print.sh <zwrt_dir>}"
CARBON="$ZWRT_DIR/package/custom/luci-theme-carbon"
JS="$CARBON/htdocs/luci-static/carbon/carbon.js"
CSS="$CARBON/htdocs/luci-static/carbon/carbon.css"

[ -f "$JS" ] || { echo "Missing Carbon JS: $JS" >&2; exit 1; }
[ -f "$CSS" ] || { echo "Missing Carbon CSS: $CSS" >&2; exit 1; }

echo "=== Patch Carbon: Pro-only mode, hide Simple/Pro switch ==="
python3 - "$JS" <<'PY'
from pathlib import Path
import sys

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
# Default to Pro (complete menu) instead of Simple (hand-picked entries).
text = text.replace("store.get('carbon.mode', 'simple')",
                    "store.get('carbon.mode', 'pro')")
p.write_text(text, encoding="utf-8")
PY

# Hide the sidebar mode switch host (#cb-mode) so the Simple entry is gone.
if ! grep -q "Print-server build: Pro-only" "$CSS"; then
	printf '\n/* Print-server build: Pro-only, hide Simple/Pro switch */\n#cb-mode{display:none !important;}\n' >> "$CSS"
fi

echo "Carbon patched: Pro-only, switch hidden"
