local wezterm = require 'wezterm'

local config = wezterm.config_builder()

-- 与 Alacritty 对齐：Cascadia Mono 11pt @161dpi + dark_plus。
-- X11+i3 改 DPI 会触发 WezTerm 的 tiling 重排 bug，所以 DPI 固定，按屏幕缩放字号。
config.font = wezterm.font_with_fallback({
  'Cascadia Mono',
  'Noto Sans CJK SC',
})
config.font_dirs = { '/home/youchengzhang/.local/share/fonts/ttf/static' }
config.font_size = 11.0
config.dpi = 161.0
config.dpi_by_screen = {
  ['DP-0'] = 161.0, -- 4K
  ['DP-7'] = 161.0, -- 2K portrait：DPI 固定，字号按 109/161 缩放
}
-- Alacritty 默认不把 bold 映射成 bright（ls 的 di=01;34、zsh prompt 的 bold green/blue 都受影响）
config.bold_brightens_ansi_colors = 'No'
config.default_cursor_style = 'SteadyBlock'
config.scrollback_lines = 10000
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
config.adjust_window_size_when_changing_font_size = false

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

-- DP-0 4K 161dpi，DP-7 2K portrait 109dpi；后者按比例缩小字号。
local screen_dpi = { ['DP-0'] = 161.0, ['DP-7'] = 109.0 }
local base_dpi = 161.0
local base_font_size = 11.0

local function sync_screen_font(window)
  if not window:is_focused() then return end
  local gui = wezterm.gui
  if not gui then return end
  local ok, screens = pcall(gui.screens)
  if not ok or not screens.active then return end
  local size = base_font_size * (screen_dpi[screens.active.name] or base_dpi) / base_dpi
  local overrides = window:get_config_overrides() or {}
  if math.abs((overrides.font_size or base_font_size) - size) < 0.001 then return end
  overrides.font_size = size
  window:set_config_overrides(overrides)
end

wezterm.on('window-focus-changed', sync_screen_font)
wezterm.on('window-resized', sync_screen_font)
wezterm.on('update-status', sync_screen_font)

return config
