-- Workspaces as kanji numerals, each followed by the icons of its open apps.
-- The current workspace carries a red seal, the app you're in is underlined.
local style = require("themes.ma.style")
local japanese = require("themes.ma.japanese")

local seal = 20
local icon_size = 18
local max_apps = 10 -- per workspace; any more are counted as "+2"

local spaces = {}
local front_name = ""
local menus_open = false

local function edge(name) sbar.add("item", name, { width = 4 }) end
edge("space.start")

for i = 1, 10 do
  local numeral = sbar.add("space", "space." .. i, {
    space = i,
    padding_left = i > 1 and 8 or 0,
    padding_right = 6,
    icon = {
      string = japanese.number(i),
      -- Not Mincho here: it draws 一 too thin to see on the seal
      font = { family = "Hiragino Sans", style = "W7", size = 13.0 },
      width = seal,
      align = "center",
      color = style.ink(0.6),
      background = { drawing = true, height = seal, corner_radius = 3, color = style.clear },
    },
    label = { drawing = false },
  })

  local state = { selected = false, apps = {} }
  spaces[i] = state

  local function focus_space() sbar.exec("yabai -m space --focus " .. i) end

  -- Icon slots are made the first time they're needed: SketchyBar goes through
  -- every item on each redraw, so 100 waiting ones would cost more than the rest
  local slots = {}
  local more -- the "+2", only made for a workspace that needs it

  -- New items start at the end of the bar. Put this workspace's icons behind its
  -- numeral, all in one command so they can't end up out of order.
  local function put_in_order()
    local command, before = "sketchybar", numeral.name
    for _, slot in ipairs(slots) do
      command = command .. " --move " .. slot.name .. " after " .. before
      before = slot.name
    end
    if more then command = command .. " --move " .. more.name .. " after " .. before end
    sbar.exec(command)
  end

  local function add_slot(n)
    local slot = sbar.add("space", "apps." .. i .. "." .. n, {
      space = i,
      drawing = false,
      padding_right = 4,
      icon = {
        string = "",
        width = icon_size,
        background = { drawing = true, color = style.clear, image = { scale = 0.6 } },
      },
      label = { drawing = false },
      -- The underline
      background = { drawing = true, height = 2, corner_radius = 1, y_offset = -11, color = style.clear },
    })
    slots[n] = slot

    -- Jump to the app, or just to the workspace if its window is gone
    slot:subscribe("mouse.clicked", function()
      local app = state.apps[n]
      sbar.exec("yabai -m query --windows --space " .. i, function(windows)
        for _, window in ipairs(type(windows) == "table" and windows or {}) do
          if window.app == app then
            sbar.exec("yabai -m window --focus " .. math.floor(window.id))
            return
          end
        end
        focus_space()
      end)
    end)
  end

  local last_look
  function state.render_numeral()
    -- Only when it really changes: an animation redraws the bar 60 times a second
    local look = (state.selected and "here" or "away") .. (#state.apps > 0 and " used" or " empty")
    if look == last_look then return end
    last_look = look
    sbar.animate("tanh", 12, function()
      numeral:set({ icon = {
        color = style.ink((state.selected or #state.apps > 0) and 1 or 0.6),
        background = { color = state.selected and style.red or style.fade(style.red, 0) },
      } })
    end)
  end

  local underlined = {}
  function state.render_underline()
    for n, slot in ipairs(slots) do
      local here = state.selected and state.apps[n] == front_name
      if here ~= underlined[n] then
        underlined[n] = here
        slot:set({ background = { color = here and style.washi or style.clear } })
      end
    end
  end

  function state.render_apps()
    local added = false
    for n = #slots + 1, math.min(#state.apps, max_apps) do
      add_slot(n)
      added = true
    end
    for n, slot in ipairs(slots) do
      local app = state.apps[n]
      if app then
        slot:set({ drawing = not menus_open, icon = { background = { image = "app." .. app } } })
      else
        slot:set({ drawing = false })
      end
    end
    local extra = #state.apps - max_apps
    if extra > 0 and not more then
      more = sbar.add("space", "apps." .. i .. ".more", {
        space = i,
        padding_right = 4,
        icon = { drawing = false },
        label = { font = style.font(11.0), color = style.ink(0.75) },
      })
      added = true
    end
    if added then put_in_order() end
    if more then more:set({ drawing = extra > 0 and not menus_open, label = "+" .. extra }) end
    state.render_underline()
  end

  numeral:subscribe("space_change", function(env)
    state.selected = env.SELECTED == "true"
    state.render_numeral()
    state.render_underline()
  end)
  numeral:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
      sbar.exec("yabai -m space --destroy " .. i)
    else
      focus_space()
    end
  end)
end

edge("space.end")
sbar.add("bracket", "space.frame", { "/space\\..*/" }, { background = style.frame })

local front_app = sbar.add("item", "front_app", {
  display = "active",
  updates = true,
  padding_left = 14,
  icon = { drawing = false },
  label = { font = style.font(13.0), color = style.washi },
})

front_app:subscribe("front_app_switched", function(env)
  front_name = env.INFO
  front_app:set({ label = front_name })
  for _, state in ipairs(spaces) do state.render_underline() end
end)
front_app:subscribe("mouse.clicked", function() sbar.trigger("ma_toggle_menus") end)

local windows = sbar.add("item", { drawing = false, updates = true })
windows:subscribe("space_windows_change", function(env)
  local state = spaces[env.INFO.space]
  if not state then return end
  local names = {}
  for app in pairs(env.INFO.apps) do names[#names + 1] = app end
  table.sort(names) -- keep the icons in the same order every time
  if table.concat(names, "\n") == table.concat(state.apps, "\n") then return end
  state.apps = names
  state.render_numeral()
  state.render_apps()
end)
windows:subscribe("ma_toggle_menus", function()
  menus_open = not menus_open
  for _, state in ipairs(spaces) do state.render_apps() end
end)
