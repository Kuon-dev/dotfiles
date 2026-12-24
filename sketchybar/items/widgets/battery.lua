local icons = require("icons")
local colors = require("colors")
local settings = require("settings")

local battery = sbar.add("item", "widgets.battery", {
  position = "right",
  icon = {
    font = {
      style = settings.font.style_map["Regular"],
      size = 19.0,
    }
  },
  label = { font = { family = settings.font.numbers } },
  update_freq = 180,
  popup = { align = "center" }
})

local remaining_time = sbar.add("item", {
  position = "popup." .. battery.name,
  icon = {
    string = "Time remaining:",
    width = 100,
    align = "left"
  },
  label = {
    string = "??:??h",
    width = 100,
    align = "right"
  },
})

-- NOTE: We read battery state from `ioreg` (AppleSmartBattery) instead of
-- `pmset -g batt`. On this machine `pmset` blocks for ~60s per call (a powerd
-- hang), which froze the widget (and, when read synchronously, the whole bar).
-- `ioreg` returns the same data instantly.
local BATTERY_CMD = "ioreg -rc AppleSmartBattery"

local function update_battery()
  sbar.exec(BATTERY_CMD, function(info)
    if not info or info == "" then return end

    -- Percentage: CurrentCapacity / MaxCapacity. On Apple Silicon MaxCapacity
    -- is already 100 (so CurrentCapacity is a percent); the ratio is correct
    -- either way.
    local _, _, cur = info:find('"CurrentCapacity"%s*=%s*(%d+)')
    local _, _, max = info:find('"MaxCapacity"%s*=%s*(%d+)')
    local charge = nil
    if cur and max and tonumber(max) > 0 then
      charge = math.floor(tonumber(cur) / tonumber(max) * 100 + 0.5)
    elseif cur then
      charge = tonumber(cur)
    end
    local found = charge ~= nil

    local label = found and (charge .. "%") or "?"

    local _, _, ext = info:find('"ExternalConnected"%s*=%s*(%a+)')
    local on_ac = (ext == "Yes")

    local icon = "!"
    local color = colors.green

    if on_ac then
      icon = icons.battery.charging
    else
      if found and charge > 80 then
        icon = icons.battery._100
      elseif found and charge > 60 then
        icon = icons.battery._75
      elseif found and charge > 40 then
        icon = icons.battery._50
      elseif found and charge > 20 then
        icon = icons.battery._25
        color = colors.orange
      else
        icon = icons.battery._0
        color = colors.red
      end
    end

    local lead = ""
    if found and charge < 10 then
      lead = "0"
    end

    battery:set({
      icon = {
        string = icon,
        color = color
      },
      label = { string = lead .. label },
    })
  end)
end

battery:subscribe({"routine", "power_source_change", "system_woke", "forced"}, update_battery)

battery:subscribe("mouse.clicked", function(env)
  local drawing = battery:query().popup.drawing
  battery:set( { popup = { drawing = "toggle" } })

  if drawing == "off" then
    sbar.exec(BATTERY_CMD, function(info)
      if not info then return end
      local label = "No estimate"
      local _, _, fully = info:find('"FullyCharged"%s*=%s*(%a+)')
      local _, _, ext = info:find('"ExternalConnected"%s*=%s*(%a+)')

      -- On battery use TimeRemaining, on AC use AvgTimeToFull. 65535 = N/A.
      local key = (ext == "Yes") and '"AvgTimeToFull"%s*=%s*(%d+)'
                                  or '"TimeRemaining"%s*=%s*(%d+)'
      local _, _, mins = info:find(key)
      mins = mins and tonumber(mins)

      if fully == "Yes" then
        label = "Charged"
      elseif mins and mins > 0 and mins < 65535 then
        label = string.format("%d:%02dh", math.floor(mins / 60), mins % 60)
      elseif ext == "Yes" then
        label = "Charging"
      end

      remaining_time:set({ label = label })
    end)
  end
end)

sbar.add("bracket", "widgets.battery.bracket", { battery.name }, {
  background = { color = colors.bg1 }
})

sbar.add("item", "widgets.battery.padding", {
  position = "right",
  width = settings.group_paddings
})

-- Populate immediately on load (async / non-blocking).
update_battery()
