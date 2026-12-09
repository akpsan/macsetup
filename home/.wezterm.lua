-- WezTerm config: purple "Aurora" theme to match SketchyBar + AeroSpace setup
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Font
config.font = wezterm.font 'MesloLGS Nerd Font'
config.font_size = 20.0
config.adjust_window_size_when_changing_font_size = false -- let AeroSpace own the window size
-- Open at the size AeroSpace tiles a lone window to (140x39), so a new window
-- isn't resized right after the shell draws its prompt (which made it jump)
config.initial_cols = 140
config.initial_rows = 39

-- Window: no title bar (still resizable), translucent with blur, comfortable padding
config.window_decorations = 'RESIZE'
config.window_background_opacity = 0.90
config.macos_window_background_blur = 30
config.window_padding = { left = 14, right = 14, top = 12, bottom = 8 }
config.native_macos_fullscreen_mode = false

-- Tab bar styled like a tmux status line: path on the left, tabs centred,
-- CPU / memory / Wi-Fi on the right. Always shown at the bottom.
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 24
config.status_update_interval = 2000

-- Colors: "Shibuya" palette (blood red / magenta / violet on near-black)
config.colors = {
  background = '#120810',
  foreground = '#f3e6ea',
  cursor_bg = '#e8466a',
  cursor_fg = '#120810',
  cursor_border = '#e8466a',
  selection_bg = '#5c1a33',
  selection_fg = '#ffffff',
  ansi = { '#1e0e17', '#e8466a', '#8fd694', '#ffb067', '#7f8cff', '#c75ba8', '#5fd3e6', '#e9d9df' },
  brights = { '#5e3a4a', '#ff6f8c', '#b0eeb4', '#ffc98f', '#a5aeff', '#e48ccb', '#94e6f2', '#ffffff' },
  tab_bar = {
    background = 'rgba(0, 0, 0, 0)',
    active_tab = { bg_color = '#e8466a', fg_color = '#120810', intensity = 'Bold' },
    inactive_tab = { bg_color = 'rgba(0, 0, 0, 0)', fg_color = '#a3808e' },
    inactive_tab_hover = { bg_color = '#3a1424', fg_color = '#f3e6ea' },
  },
}

-- Cursor
config.default_cursor_style = 'BlinkingBlock'
config.cursor_blink_rate = 600

-- Cmd+K: clear scrollback, then Ctrl+L so zsh redraws the prompt at the bottom
config.keys = {
  {
    key = 'k',
    mods = 'CMD',
    action = wezterm.action.Multiple {
      wezterm.action.ClearScrollback 'ScrollbackAndViewport',
      wezterm.action.SendKey { key = 'l', mods = 'CTRL' },
    },
  },
}

-- ── Status line pieces ──────────────────────────────────────────────
local C = {
  dim = '#a3808e', text = '#f3e6ea', accent = '#e8466a', box = '#3a1424',
  blue = '#5fd3e6', green = '#c75ba8', red = '#ff4d5e', bg = '#120810',
}
local ICON_DIR, ICON_CPU, ICON_MEM = '󰉋', '', '󰍛'
local ICON_WIFI_ON, ICON_WIFI_OFF = '󰖩', '󰖪'

local function basename(s) return (s or ''):gsub('(.*[/\\])(.*)', '%2') end

-- Short tab name: the running program (zsh, nvim, ...).
-- Works with both pane info (tab title event) and live pane objects.
local function field(obj, key, method)
  local ok, v = pcall(function() return obj[key] end)
  if ok and v ~= nil then return v end
  ok, v = pcall(function() return obj[method](obj) end)
  if ok then return v end
  return nil
end
local function tab_name(pane)
  local path = field(pane, 'foreground_process_name', 'get_foreground_process_name') or ''
  local proc = basename(path)
  -- Version-named binaries (e.g. ~/.local/share/claude/versions/2.1.340): use the app's folder name
  if proc:match('^%d[%d%.]*$') then
    proc = path:match('([^/]+)/versions/[^/]+$') or proc
  end
  if proc == '' then proc = field(pane, 'title', 'get_title') or '' end
  return proc
end

wezterm.on('format-tab-title', function(tab)
  local label = ' ' .. (tab.tab_index + 1) .. ': ' .. tab_name(tab.active_pane) .. ' '
  if tab.is_active then
    return { { Background = { Color = C.accent } }, { Foreground = { Color = C.bg } },
             { Attribute = { Intensity = 'Bold' } }, { Text = label } }
  end
  return { { Foreground = { Color = C.dim } }, { Text = label } }
end)

-- System stats, refreshed at most every 3 seconds
local stats = { t = 0, cpu = '--', mem = '--', wifi = true }
local ncpu = nil
local function refresh_stats()
  if os.time() - stats.t < 3 then return end
  stats.t = os.time()
  if not ncpu then
    local ok, out = wezterm.run_child_process { 'sysctl', '-n', 'hw.ncpu' }
    ncpu = ok and tonumber(out) or 8
  end
  local ok, out = wezterm.run_child_process { 'ps', '-A', '-o', '%cpu=' }
  if ok then
    local sum = 0
    for v in out:gmatch('[%d%.]+') do sum = sum + tonumber(v) end
    stats.cpu = string.format('%.1f%%', math.min(sum / ncpu, 100))
  end
  ok, out = wezterm.run_child_process { 'memory_pressure', '-Q' }
  if ok then
    local free = out:match('(%d+)%%')
    if free then stats.mem = string.format('%d%%', 100 - tonumber(free)) end
  end
  ok, out = wezterm.run_child_process { 'networksetup', '-getairportpower', 'en0' }
  if ok then stats.wifi = out:match('On') ~= nil end
end

wezterm.on('update-status', function(window, pane)
  refresh_stats()

  -- Left: current folder, shown relative to ~
  local cwd = pane:get_current_working_dir()
  local path = ''
  if cwd then path = (type(cwd) == 'userdata' or type(cwd) == 'table') and (cwd.file_path or '') or tostring(cwd) end
  path = path:gsub('^file://[^/]*', ''):gsub('^' .. wezterm.home_dir:gsub('%p', '%%%0'), '~'):gsub('/$', '')
  if path == '' then path = '~' end
  local left_text = ' ' .. ICON_DIR .. ' ' .. path .. ' '

  -- Pad so the tabs sit in the middle of the bar
  local tabs_w = 0
  for _, t in ipairs(window:mux_window():tabs_with_info()) do
    tabs_w = tabs_w + wezterm.column_width(' ' .. (t.index + 1) .. ': ' .. tab_name(t.tab:active_pane()) .. ' ')
  end
  local cols = window:active_tab():get_size().cols
  local pad = math.max(1, math.floor((cols - tabs_w) / 2) - wezterm.column_width(left_text) - 1)

  window:set_left_status(wezterm.format {
    { Background = { Color = C.box } }, { Foreground = { Color = C.text } }, { Text = left_text },
    'ResetAttributes', { Text = string.rep(' ', pad) },
  })

  window:set_right_status(wezterm.format {
    { Foreground = { Color = C.blue } }, { Text = ICON_CPU .. ' ' .. stats.cpu .. '  ' },
    { Foreground = { Color = C.dim } }, { Text = '│  ' },
    { Foreground = { Color = C.green } }, { Text = ICON_MEM .. ' ' .. stats.mem .. '  ' },
    { Foreground = { Color = C.dim } }, { Text = '│  ' },
    { Foreground = { Color = stats.wifi and C.text or C.red } },
    { Text = (stats.wifi and ICON_WIFI_ON .. ' on' or ICON_WIFI_OFF .. ' off') .. ' ' },
  })
end)

return config
