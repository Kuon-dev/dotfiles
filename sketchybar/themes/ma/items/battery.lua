-- Battery. Click for the time left, or the time until it's full.
local style = require("themes.ma.style")
local stat = require("themes.ma.stat")
local icons = require("themes.ma.icons")
local popup = require("themes.ma.popup")

local battery = stat.add("battery", icons.battery[5], style.wakatake)
battery.item:set({ update_freq = 60, popup = { align = "center" } })

popup.space(battery.item.name)
local remaining = popup.pair(battery.item.name, "Time left", 180)
popup.space(battery.item.name)

-- ioreg, not pmset: pmset takes about a minute to answer on this Mac.
local function read(callback)
  sbar.exec("ioreg -rc AppleSmartBattery", function(info)
    if type(info) ~= "string" or info == "" then return end
    local function number(key) return tonumber(info:match('"' .. key .. '"%s*=%s*(%d+)')) end
    local function yes(key) return info:match('"' .. key .. '"%s*=%s*(%a+)') == "Yes" end
    local now, max = number("CurrentCapacity"), number("MaxCapacity")
    if not now then return end
    callback({
      charge = (max and max > 0) and math.floor(now / max * 100 + 0.5) or now,
      plugged = yes("ExternalConnected"),
      full = yes("FullyCharged"),
      minutes = yes("ExternalConnected") and number("AvgTimeToFull") or number("TimeRemaining"),
    })
  end)
end

local function update()
  read(function(b)
    battery.icon(b.plugged and icons.charging or icons.battery[math.floor(b.charge / 25 + 0.5) + 1])
    battery.set(b.charge .. "%", b.charge / 100, not b.plugged and b.charge <= 20)

    local time = "no estimate"
    if b.full then
      time = "full"
    elseif b.minutes and b.minutes > 0 and b.minutes < 65535 then
      time = string.format("%d:%02d", b.minutes // 60, b.minutes % 60)
    end
    remaining:set({ icon = b.plugged and "Full in" or "Time left", label = time })
  end)
end

battery.item:subscribe({ "routine", "forced", "power_source_change", "system_woke" }, update)
battery.item:subscribe("mouse.clicked", function() popup.toggle(battery.item, update) end)
popup.close_on_leave(battery.item)
update()
