-- What the Kalipso program changes in wezterm-config's wezterm.lua, which is base.lua here.
local wezterm = require 'wezterm'
local act = wezterm.action
-- Not require: its search path ignores --config-file, so it wouldn't look next to this file.
local config = dofile(wezterm.config_dir .. '/base.lua')

config.font_dirs = { 'fonts' } -- Relative to this file.
config.check_for_updates = false -- It would point at WezTerm's releases, not Kalipso's.
config.default_prog = nil -- The login shell. /bin/bash isn't everywhere.
-- kalipso-cli's footer is its last row: no padding under it, only what's left of a row.
if config.window_padding then
  config.window_padding.bottom = 0
end
-- Lets kalipso-cli tell Shift+Enter from Enter, for new lines in Claude. Only programs that ask get it.
config.enable_kitty_keyboard = true

-- kalipso-cli asks the window for things through user variables:
--   KALIPSO_OPACITY  the window's opacity in percent, from the Layout popover.
--   KALIPSO_THEME    which of base.lua's themes kalipso-cli wears, 0 for none, for the window's
--                    other panes, its splits, to wear it too.
--   KALIPSO_DO       `split Up|Down|Left|Right`, `tab`, `window`, `next` or `previous`, then a
--                    count, so asking the same again is still a change.
--   KALIPSO_EDGE     `first` or `last` when Alt+← or Alt+→ would walk out of its tabs.
-- Opacity and theme are also read on each status update: one set as the window opens comes
-- before it listens.
local themes = {} -- The theme each window was given last, to give it only once.
local function follow(window, pane)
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
    if theme == '0' then
      overrides.colors = nil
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
end

if wezterm.target_triple:find 'windows' then
  config.default_prog = { 'powershell.exe', '-NoLogo' }
end
if not wezterm.target_triple:find 'linux' then
  config.window_decorations = 'RESIZE' -- Otherwise the window can't be resized.
end

return config
