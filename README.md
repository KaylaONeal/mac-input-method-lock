# mac-input-method-lock

让 macOS 锁定使用**微信输入法**（WeChat IME）。每次切换 App 时自动切回微信输入法，解决 macOS 老是把你跳回系统默认输入法的问题。

基于 [Hammerspoon](https://www.hammerspoon.org/)，~30 行 Lua。

## 它解决什么问题

macOS 的「自动切换到文稿匹配的输入法」会按 App 记忆输入法。即使关掉这个选项，某些 App 激活时仍然会拽你回到默认输入法。这个脚本在每次 App 激活时**重新断言**微信输入法。

**仍然保留临时切英文的能力**：App 内你按 Caps Lock 或快捷键切到英文不会被打断 —— 只在下次切 App 时才会切回微信输入法。

## 一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/KaylaONeal/mac-input-method-lock/main/install.sh | bash
```

脚本会：

1. 检测并通过 Homebrew 安装 Hammerspoon（如果还没装）
2. 把 `ime-lock.lua` 放到 `~/.hammerspoon/`
3. 在 `~/.hammerspoon/init.lua` 里注册 `require("ime-lock")`（幂等）
4. 启动或重载 Hammerspoon

首次启动 Hammerspoon 时需要在 **系统设置 → 隐私与安全性 → 辅助功能** 里给它权限。

还需要装好 [微信输入法](https://z.weixin.qq.com/)。

## 自定义微信输入法 Source ID

默认 ID 是 `com.tencent.inputmethod.wetype.pinyin`。如果你装的版本 ID 不一样，先用 Hammerspoon Console 查（菜单栏 → Console）：

```lua
hs.keycodes.currentSourceID()
```

然后编辑 `~/.hammerspoon/init.lua`：

```lua
local ime = require("ime-lock")
ime.setTarget("你的.source.id")
```

菜单栏 → Reload Config 生效。

## 原理

```lua
hs.application.watcher.new(function(_, eventType, _)
    if eventType == hs.application.watcher.activated then
        hs.timer.doAfter(0.05, switchToTarget)
    end
end):start()
```

监听 App 激活事件，延迟 50ms（等 App 完成激活）后把输入源切回微信输入法。

## 卸载

```bash
curl -fsSL https://raw.githubusercontent.com/KaylaONeal/mac-input-method-lock/main/uninstall.sh | bash
```

会删掉 `~/.hammerspoon/ime-lock.lua` 并清理 `init.lua` 里的 `require`（备份到 `init.lua.bak`）。

## License

MIT
