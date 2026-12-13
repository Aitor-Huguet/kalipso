-- What the Kalipso program changes in wezterm-config's wezterm.lua, which is base.lua here.
local wezterm = require 'wezterm'
local act = wezterm.action
-- Not require: its search path ignores --config-file, so it wouldn't look next to this file.
local config = dofile(wezterm.config_dir .. '/base.lua')

config.font_dirs = { 'fonts' } -- Relative to this file.
config.check_for_updates = false -- It would point at WezTerm's releases, not Kalipso's.
config.default_prog = nil -- The login shell. /bin/bash isn't everywhere.
-- The padding around kalipso-cli is worked out from the window's size, see `fit`.
-- Lets kalipso-cli tell Shift+Enter from Enter, for new lines in Claude. Only programs that ask get it.
config.enable_kitty_keyboard = true

-- kalipso-cli asks the window for things through user variables:
--   KALIPSO_OPACITY  the window's opacity in percent, from the Layout popover.
--   KALIPSO_THEME    the theme kalipso-cli wears, for the window's other panes, its splits, to
--                    wear it too: the number of one of base.lua's, 0 for none, or else its
--                    colors, background, foreground and cursor, then a gradient's from the top.
--   KALIPSO_DO       `split Up|Down|Left|Right`, `tab`, `window`, `next` or `previous`, then a
--                    count, so asking the same again is still a change.
--   KALIPSO_EDGE     `first` or `last` when Alt+← or Alt+→ would walk out of its tabs.
-- Opacity and theme are also read on each status update: one set as the window opens comes
-- before it listens.
local themes = {} -- The theme each window was given last, to give it only once.

local shared = config.colors or {} -- base.lua's first theme, whose ANSI colors every theme has.
-- `part` of color `b` mixed into color `a`, both as #RRGGBB.
local function mix(a, b, part)
  local out = '#'
  for i = 2, 6, 2 do
    local x, y = tonumber(a:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
    out = out .. string.format('%02X', math.floor(x + (y - x) * part + 0.5))
  end
  return out
end
-- A theme base.lua hasn't got, from KALIPSO_THEME's colors, as base.lua makes its own, and its
-- gradient if it has one. Nil for a number.
local function theme_of(spec)
  local c = {}
  for hex in spec:gmatch '#%x%x%x%x%x%x' do
    c[#c + 1] = hex
  end
  if #c < 3 then
    return nil
  end
  local background, foreground, cursor = c[1], c[2], c[3]
  local selection = mix(background, cursor, 0.3)
  local gradient = #c > 3 and { orientation = 'Vertical', colors = { table.unpack(c, 4) } } or nil
  return {
    background = background,
    foreground = foreground,
    cursor_bg = cursor,
    cursor_fg = background,
    cursor_border = cursor,
    selection_bg = selection,
    selection_fg = '#FFFFFF',
    split = cursor,
    ansi = shared.ansi,
    brights = shared.brights,
    tab_bar = {
      background = background,
      active_tab = { bg_color = selection, fg_color = foreground, intensity = 'Bold' },
      inactive_tab = { bg_color = background, fg_color = '#888888' },
      inactive_tab_hover = { bg_color = selection, fg_color = foreground },
      new_tab = { bg_color = background, fg_color = foreground },
    },
  }, gradient
end

-- base.lua's themes have no gradient: one picked, from kalipso-cli or Alt+1…0, takes it away.
for i = 1, 10 do
  wezterm.on('trigger-theme-' .. i, function(window)
    local overrides = window:get_config_overrides() or {}
    if overrides.window_background_gradient then
      overrides.window_background_gradient = nil
      window:set_config_overrides(overrides)
    end
  end)
end

-- The window holds whole rows, so what's left of them is the margin over kalipso-cli's top
-- borders and under its footer. It's split evenly between the two, and is at least `least`
-- pixels on each: as many rows as fit with that, and a little room at both edges. A fixed padding
-- would put the leftover under the footer. The tab bar is a row high, so it changes nothing.
-- The sides get as many columns as leave them closest to that margin, also split evenly.
local least = 4
local function fit(window, pane)
  local dims = pane:get_dimensions()
  if not config.window_padding or dims.viewport_rows == 0 or dims.cols == 0 then
    return
  end
  local size = window:get_dimensions()
  local row = dims.pixel_height / dims.viewport_rows
  local spare = math.floor((size.pixel_height - 2 * least) % row) + 2 * least
  local top, bottom = spare // 2, spare - spare // 2
  local column = dims.pixel_width / dims.cols
  local columns = math.floor((size.pixel_width - 2 * top) / column + 0.5)
  spare = math.floor(size.pixel_width - columns * column)
  if spare < 2 * least then
    spare = math.floor(spare + column)
  end
  local left, right = spare // 2, spare - spare // 2
  local overrides = window:get_config_overrides() or {}
  local now = overrides.window_padding or {}
  if now.top ~= top or now.bottom ~= bottom or now.left ~= left or now.right ~= right then
    overrides.window_padding = { left = left, right = right, top = top, bottom = bottom }
    window:set_config_overrides(overrides)
  end
end
wezterm.on('window-resized', fit)

local function follow(window, pane)
  fit(window, pane) -- Also when the font's size changes, which isn't a resize.
  local vars = pane:get_user_vars()
  local overrides = window:get_config_overrides() or {}
  local percent = tonumber(vars.KALIPSO_OPACITY)
  if percent and overrides.window_background_opacity ~= percent / 100 then
    overrides.window_background_opacity = percent / 100
    window:set_config_overrides(overrides)
  end
  local theme, id = vars.KALIPSO_THEME, window:window_id()
  if theme and themes[id] ~= theme then
    themes[id] = theme
    local colors, gradient = theme_of(theme)
    if colors or theme == '0' then
      overrides.colors = colors
      overrides.window_background_gradient = gradient
      window:set_config_overrides(overrides)
    else
      wezterm.emit('trigger-theme-' .. theme, window, pane) -- base.lua's Alt+1…0.
    end
  end
end

local unix = not wezterm.target_triple:find 'windows'
-- A new kalipso-cli on its welcome, to pick the project it opens: a project of its own, with its
-- own session. The window's program finds it the same way.
local welcome = {
  args = { 'sh', '-c', 'PATH="$HOME/.local/bin:$PATH" exec kalipso-cli' },
  cwd = wezterm.home_dir,
  set_environment_variables = { KALIPSO_WELCOME = '1' },
}

wezterm.on('update-status', follow)
wezterm.on('user-var-changed', function(window, pane, name, value)
  follow(window, pane)
  if name ~= 'KALIPSO_DO' then
    return
  end
  local what, side = value:match '^(%a+) ?(%a*)'
  if what == 'split' then
    window:perform_action(act.SplitPane { direction = side, size = { Percent = 50 } }, pane)
  elseif what == 'tab' and unix then
    window:perform_action(act.SpawnCommandInNewTab(welcome), pane)
  elseif what == 'window' and unix then
    window:perform_action(act.SpawnCommandInNewWindow(welcome), pane)
  elseif what == 'next' or what == 'previous' then
    window:perform_action(act.ActivateTabRelative(what == 'next' and 1 or -1), pane)
  end
end)

-- Alt+arrows walk kalipso-cli's tabs and on into the panes beside it, as if theirs were more
-- tabs: across with ← and →, and up and down with ↑ and ↓, which kalipso-cli has no use for.
local function is_kalipso(pane)
  return pane:get_user_vars().KALIPSO == '1' and pane:is_alt_screen_active()
end
local function walk(side)
  return wezterm.action_callback(function(window, pane)
    local tab = pane:tab()
    local beside = tab and tab:get_pane_direction(side)
    if is_kalipso(pane) then
      local edge = side == 'Left' and 'first' or 'last'
      if not (beside and pane:get_user_vars().KALIPSO_EDGE == edge) then
        -- Its next tab, or round to its first.
        return window:perform_action(act.SendKey { key = side .. 'Arrow', mods = 'ALT' }, pane)
      end
    end
    if beside then
      beside:activate()
      if is_kalipso(beside) then
        -- In at the end nearest: its first tab from the left, its last from the right.
        local key = side == 'Right' and 'Home' or 'End'
        window:perform_action(act.SendKey { key = key, mods = 'ALT' }, beside)
      end
    end
  end)
end
for _, key in ipairs(config.keys) do
  local side = key.mods == 'ALT' and key.key:match '^(%a+)Arrow$'
  if side == 'Left' or side == 'Right' then
    key.action = walk(side)
  elseif side then
    key.action = act.ActivatePaneDirection(side)
  end
end
-- A tab with kalipso-cli in it is named after its project, which kalipso-cli makes its title,
-- even while a split beside it has the focus.
wezterm.on('format-tab-title', function(tab, _, _, _, _, max_width)
  for _, pane in ipairs(tab.panes) do
    if pane.user_vars.KALIPSO == '1' then
      local title = string.format(' %d: %s ', tab.tab_index + 1, pane.title)
      return wezterm.truncate_right(title, max_width)
    end
  end
end)

if unix then
  -- A new Kalipso in a new tab, not a shell, by key or the tab bar's +. Ctrl+Tab and
  -- Ctrl+PgUp/PgDn switch between them.
  table.insert(config.keys, { key = 't', mods = 'CTRL|SHIFT', action = act.SpawnCommandInNewTab(welcome) })
  wezterm.on('new-tab-button-click', function(window, pane, button)
    if button == 'Left' then
      window:perform_action(act.SpawnCommandInNewTab(welcome), pane)
      return false
    end
  end)
end

if wezterm.target_triple:find 'linux' then
  -- AltGr+←/→ switch project tabs too. WezTerm hides AltGr from bindings and programs, so
  -- AltGr+← comes as a plain ←, but its press can be bound: it readies ← and → for one switch,
  -- for a moment. Any other key goes on as usual, as AltGr+2's @ does. Where Right Alt is a
  -- plain Alt, as in US layouts, its ← comes with Alt and goes on to the Alt+← above.
  -- AltGr tapped, then 1…9 goes to that tab: held, AltGr turns the digits into | @ # and the
  -- like, which still type.
  -- ponytail: WezTerm never reports AltGr's release, so AltGr tapped alone and then ← within the
  -- timeout switches too.
  table.insert(config.keys, {
    key = 'phys:RightAlt',
    action = act.ActivateKeyTable {
      name = 'altgr',
      one_shot = true,
      until_unknown = true,
      replace_current = true, -- AltGr pressed twice readies one switch, not two.
      timeout_milliseconds = 1500,
    },
  })
  config.key_tables = config.key_tables or {}
  config.key_tables.altgr = {
    { key = 'LeftArrow', action = act.ActivateTabRelative(-1) },
    { key = 'RightArrow', action = act.ActivateTabRelative(1) },
  }
  for number = 1, 9 do
    table.insert(config.key_tables.altgr, { key = tostring(number), action = act.ActivateTab(number - 1) })
  end
end

if wezterm.target_triple:find 'windows' then
  config.default_prog = { 'powershell.exe', '-NoLogo' }
end
if not wezterm.target_triple:find 'linux' then
  config.window_decorations = 'RESIZE' -- Otherwise the window can't be resized.
end

return config
