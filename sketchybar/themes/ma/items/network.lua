-- Network: download over upload. The icon turns red when offline. Click for details.
local style = require("themes.ma.style")
local stat = require("themes.ma.stat")
local icons = require("themes.ma.icons")
local popup = require("themes.ma.popup")

sbar.exec("killall network_load >/dev/null; $CONFIG_DIR/helpers/event_providers/network_load/bin/network_load en0 network_update 2.0")

stat.divider()
local network = sbar.add("item", "ma.network", {
  position = "right",
  padding_right = 4,
  icon = { width = 0, y_offset = 6, font = style.font(10.5) },
  label = { width = 42, y_offset = -6, font = style.font(10.5) },
  popup = { align = "center" },
})
local symbol = sbar.add("item", "ma.network.icon", {
  position = "right",
  icon = { string = icons.wifi.on, width = 24, align = "center", font = style.symbol(), color = style.asagi },
  label = { drawing = false },
})
stat.include(network, symbol)

-- "020KBps" -> "20K"
local function short(speed)
  local n, unit = speed:match("^(%d+)%s*([KM]?)Bps$")
  return n and (tonumber(n) .. (unit ~= "" and unit or "B")) or speed
end

local last
network:subscribe("network_update", function(env)
  local down, up = short(env.download), short(env.upload)
  if last == down .. up then return end
  last = down .. up
  -- Idle directions fade back
  network:set({
    icon = { string = "↓ " .. down, color = style.ink(down == "0B" and 0.5 or 1) },
    label = { string = "↑ " .. up, color = style.ink(up == "0B" and 0.5 or 1) },
  })
end)

local function check()
  sbar.exec("ipconfig getifaddr en0", function(ip)
    local connected = type(ip) == "string" and ip ~= ""
    symbol:set({ icon = {
      string = connected and icons.wifi.on or icons.wifi.off,
      color = connected and style.asagi or style.red,
    } })
  end)
end
network:subscribe({ "wifi_change", "system_woke", "forced" }, check)
check()

local width = 240
popup.space(network.name)
local rows = {
  { "Wi-Fi", "ipconfig getsummary en0 | awk -F ' SSID : '  '/ SSID : / {print $2}'" },
  { "Host", "networksetup -getcomputername" },
  { "IP", "ipconfig getifaddr en0" },
  { "Mask", "networksetup -getinfo Wi-Fi | awk -F 'Subnet mask: ' '/^Subnet mask: / {print $2}'" },
  { "Router", "networksetup -getinfo Wi-Fi | awk -F 'Router: ' '/^Router: / {print $2}'" },
}
for _, row in ipairs(rows) do
  row.item = popup.pair(network.name, row[1], width)
  -- Click a row to copy it
  row.item:subscribe("mouse.clicked", function()
    if not row.value then return end
    local quoted = "'" .. row.value:gsub("'", "'\\''") .. "'"
    sbar.exec("printf %s " .. quoted .. " | pbcopy")
    row.item:set({ label = "copied" })
    sbar.delay(1, function() row.item:set({ label = row.value }) end)
  end)
end
popup.space(network.name)

local function toggle()
  popup.toggle(network, function()
    for _, row in ipairs(rows) do
      sbar.exec(row[2], function(result)
        row.value = tostring(result):gsub("%s+$", "")
        row.item:set({ label = row.value ~= "" and row.value or "–" })
      end)
    end
  end)
end
network:subscribe("mouse.clicked", toggle)
symbol:subscribe("mouse.clicked", toggle)
popup.close_on_leave(network)
