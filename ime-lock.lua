-- mac-input-method-lock
-- Re-asserts WeChat input method (微信输入法) on every app activation.
-- Inside an app, Caps Lock / shortcuts for temporary English still work —
-- next app switch puts you back on WeChat IME.

local M = {}

local TARGET_IME = "com.tencent.inputmethod.wetype.pinyin"

function M.setTarget(id)
    TARGET_IME = id
end

function M.getTarget()
    return TARGET_IME
end

local function switchToTarget()
    if hs.keycodes.currentSourceID() ~= TARGET_IME then
        hs.keycodes.currentSourceID(TARGET_IME)
    end
end

M.watcher = hs.application.watcher.new(function(_, eventType, _)
    if eventType == hs.application.watcher.activated then
        hs.timer.doAfter(0.05, switchToTarget)
    end
end)

M.watcher:start()

return M
