local wezterm = require 'wezterm'

local config = wezterm.config_builder()

-- 与 Alacritty 对齐：Cascadia Mono + dark_plus。
-- 必须用 TTF 字库并放大到 18.45pt（屏幕 161 DPI，WezTerm 按 96 排版）才和 Alacritty 11pt 等大等重。
config.font = wezterm.font_with_fallback({
  'Cascadia Mono',
  'Noto Sans CJK SC',
})
config.font_dirs = { '/home/youchengzhang/.local/share/fonts/ttf/static' }
config.font_size = 18.45
-- Alacritty 默认不把 bold 映射成 bright（ls 的 di=01;34、zsh prompt 的 bold green/blue 都受影响）
config.bold_brightens_ansi_colors = 'No'
config.default_cursor_style = 'SteadyBlock'
config.scrollback_lines = 10000
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }

config.colors = {
  foreground = '#CCCCCC',
  background = '#1F1F1F',
  cursor_bg = '#CCCCCC',
  cursor_fg = '#1F1F1F',
  cursor_border = '#CCCCCC',
  selection_fg = '#1F1F1F',
  selection_bg = '#CCCCCC',
  ansi = {
    '#000000', '#d6181b', '#6A9955', '#e4d201',
    '#569cd6', '#bc3fbc', '#4EC9B0', '#e5e5e5',
  },
  brights = {
    '#666666', '#ce9178', '#b5cea8', '#DCDCAA',
    '#9cdcfe', '#d670d6', '#9cdcfe', '#e5e5e5',
  },
}

-- 单窗口：不要 tab bar
config.enable_tab_bar = false

-- 不要内置快捷键，只留复制/粘贴
config.disable_default_key_bindings = true
config.keys = {
  { key = 'c', mods = 'CTRL|SHIFT', action = wezterm.action.CopyTo('Clipboard') },
  { key = 'v', mods = 'CTRL|SHIFT', action = wezterm.action.PasteFrom('Clipboard') },
}

return config
