-- The logo opens the Apple menu. Clicking the app name swaps the workspaces for that
-- app's menus, and 戻 (back) swaps them back.
local style = require("themes.ma.style")
local icons = require("themes.ma.icons")

local menus_bin = "$CONFIG_DIR/helpers/menus/bin/menus"
local max_menus = 15

sbar.add("event", "ma_toggle_menus")

sbar.add("item", "ma.apple", {
  icon = { string = icons.apple, font = style.symbol(15.0) },
  label = { drawing = false },
  padding_right = 14,
  click_script = menus_bin .. " -s 0",
})

local menus = {}
for i = 1, max_menus do
  menus[i] = sbar.add("item", "menu." .. i, {
    drawing = false,
    padding_right = 16,
    icon = { drawing = false },
    label = { font = style.font(13.0, i > 1), color = style.ink(i == 1 and 1 or 0.8) },
    click_script = menus_bin .. " -s " .. i,
  })
end

local back = sbar.add("item", "menu.back", {
  drawing = false,
  icon = { string = "戻", color = style.ink(0.5) },
  label = { drawing = false },
})
back:subscribe("mouse.clicked", function() sbar.trigger("ma_toggle_menus") end)

local watcher = sbar.add("item", { drawing = false, updates = true })
local open = false

local function load_menus()
  sbar.exec(menus_bin .. " -l", function(list)
    if not open then return end
    local i = 0
    for name in string.gmatch(list, "[^\r\n]+") do
      i = i + 1
      if i > max_menus then break end
      menus[i]:set({ label = name, drawing = true })
    end
    for rest = i + 1, max_menus do menus[rest]:set({ drawing = false }) end
    back:set({ drawing = true })
  end)
end

watcher:subscribe("front_app_switched", function() if open then load_menus() end end)

watcher:subscribe("ma_toggle_menus", function()
  open = not open
  sbar.set("/space\\..*/", { drawing = not open })
  sbar.set("front_app", { drawing = not open })
  if open then
    load_menus()
  else
    sbar.set("/menu\\..*/", { drawing = false })
  end
end)
