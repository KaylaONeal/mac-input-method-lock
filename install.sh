#!/usr/bin/env bash
set -euo pipefail

REPO="KaylaONeal/mac-input-method-lock"
BRANCH="${BRANCH:-main}"
RAW="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

bold() { printf "\033[1m%s\033[0m\n" "$*"; }
info() { printf "→ %s\n" "$*"; }
ok()   { printf "✓ %s\n" "$*"; }
err()  { printf "✗ %s\n" "$*" >&2; }

bold "mac-input-method-lock installer"

# 1. Hammerspoon
if [ ! -d "/Applications/Hammerspoon.app" ]; then
    info "Hammerspoon not found, installing via Homebrew…"
    if ! command -v brew >/dev/null 2>&1; then
        err "Homebrew is required. Install from https://brew.sh and re-run."
        exit 1
    fi
    brew install --cask hammerspoon
    ok "Hammerspoon installed"
else
    ok "Hammerspoon already present"
fi

# 2. Drop the Lua module
HS_DIR="$HOME/.hammerspoon"
mkdir -p "$HS_DIR"

info "Downloading ime-lock.lua → $HS_DIR/"
curl -fsSL "$RAW/ime-lock.lua" -o "$HS_DIR/ime-lock.lua"
ok "Module installed"

# 3. Wire it into init.lua (idempotent)
INIT="$HS_DIR/init.lua"
touch "$INIT"
if grep -q 'require.*ime-lock' "$INIT"; then
    ok "init.lua already loads ime-lock — skipping"
else
    info "Adding require to init.lua"
    {
        printf '\n-- mac-input-method-lock\n'
        printf 'require("ime-lock")\n'
    } >> "$INIT"
    ok "init.lua updated"
fi

# 4. Launch / reload Hammerspoon
if pgrep -xq Hammerspoon; then
    info "Reloading Hammerspoon config"
    osascript -e 'tell application "Hammerspoon" to reload' >/dev/null 2>&1 || true
else
    info "Launching Hammerspoon"
    open -a Hammerspoon
fi

cat <<'EOF'

✅ Installation complete.

First-run checklist:
  1. Grant Hammerspoon Accessibility permission when prompted
     (System Settings → Privacy & Security → Accessibility)
  2. Make sure 微信输入法 is installed: https://z.weixin.qq.com/

If your WeChat IME source ID differs from the default
(com.tencent.inputmethod.wetype.pinyin), find yours via the
Hammerspoon Console:

    hs.keycodes.currentSourceID()

Then edit ~/.hammerspoon/init.lua:

    local ime = require("ime-lock")
    ime.setTarget("your.source.id.here")

And menu bar → Reload Config.
EOF
