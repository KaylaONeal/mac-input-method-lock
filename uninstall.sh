#!/usr/bin/env bash
set -euo pipefail

HS_DIR="$HOME/.hammerspoon"

ok()   { printf "✓ %s\n" "$*"; }
info() { printf "→ %s\n" "$*"; }

if [ -f "$HS_DIR/ime-lock.lua" ]; then
    rm "$HS_DIR/ime-lock.lua"
    ok "Removed $HS_DIR/ime-lock.lua"
else
    info "No ime-lock.lua found, skipping"
fi

if [ -f "$HS_DIR/init.lua" ]; then
    # Strip the marker comment and the require line we added.
    sed -i.bak \
        -e '/-- mac-input-method-lock/d' \
        -e '/require("ime-lock")/d' \
        "$HS_DIR/init.lua"
    ok "Cleaned init.lua (backup at init.lua.bak)"
fi

if pgrep -xq Hammerspoon; then
    info "Reloading Hammerspoon config"
    osascript -e 'tell application "Hammerspoon" to reload' >/dev/null 2>&1 || true
fi

echo
echo "✅ Uninstalled. WeChat IME will no longer be auto-asserted on app switch."
