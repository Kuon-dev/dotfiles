-- Volume. The icon turns into headphones while a pair is plugged in.
-- Scroll to change it, click for a slider and the output devices.
local style = require("themes.ma.style")
local stat = require("themes.ma.stat")
local icons = require("themes.ma.icons")
local popup = require("themes.ma.popup")

local width = 220
local volume = stat.add("volume", icons.volume[5], style.sakura)
volume.item:set({ popup = { align = "center" } })

popup.space(volume.item.name)
local slider = sbar.add("slider", "ma.volume.slider", width, {
  position = "popup." .. volume.item.name,
  y_offset = 0,
  padding_left = 18,
  padding_right = 18,
  slider = {
    highlight_color = style.washi,
    background = { height = 2, corner_radius = 1, color = style.ink(0.25) },
    knob = { string = "●", drawing = true, font = style.font(9.0), color = style.washi },
  },
  background = { drawing = true, color = style.clear, height = 26 },
  click_script = 'osascript -e "set volume output volume $PERCENTAGE"',
})

local plugged, last = false, 0

local function set_icon()
  local step = last == 0 and 1 or (last <= 10 and 2 or (last <= 30 and 3 or (last <= 60 and 4 or 5)))
  volume.icon(plugged and icons.headphones or icons.volume[step])
end

volume.item:subscribe("volume_change", function(env)
  local level = tonumber(env.INFO)
  if not level then return end
  last = level
  volume.set(level .. "%", level / 100)
  set_icon()
  slider:set({ slider = { percentage = level } })
end)

local function remove_devices()
  sbar.remove("/ma\\.device\\..*/")
end

local function show_devices()
  sbar.exec("SwitchAudioSource -t output -c", function(current)
    current = current:gsub("%s+$", "")
    sbar.exec("SwitchAudioSource -a -t output", function(list)
      remove_devices()
      local i = 0
      for device in list:gmatch("[^\r\n]+") do
        i = i + 1
        local row = sbar.add("item", "ma.device." .. i, {
          position = "popup." .. volume.item.name,
          y_offset = 0,
          padding_left = 18,
          padding_right = 18,
          icon = { drawing = false },
          label = {
            string = device,
            width = width,
            font = style.font(12.0, device ~= current),
            color = style.ink(device == current and 1 or 0.55),
          },
          background = { drawing = true, color = style.clear, height = 26 },
        })
        row:subscribe("mouse.clicked", function()
          local quoted = "'" .. device:gsub("'", "'\\''") .. "'"
          sbar.exec("SwitchAudioSource -s " .. quoted, show_devices)
        end)
      end
    end)
  end)
end

volume.item:subscribe("mouse.clicked", function() popup.toggle(volume.item, show_devices) end)
volume.item:subscribe("mouse.exited.global", function()
  volume.item:set({ popup = { drawing = false } })
  remove_devices()
end)
volume.item:subscribe("mouse.scrolled", function(env)
  sbar.exec('osascript -e "set volume output volume (output volume of (get volume settings) + '
    .. env.SCROLL_DELTA .. ')"')
end)

local jack = "$CONFIG_DIR/helpers/event_providers/headphone_jack/bin/headphone_jack"
local headphones = sbar.add("item", "ma.headphones", { drawing = false, updates = true })

local function set_headphones(value)
  plugged = value
  set_icon()
end

sbar.add("event", "headphone_jack_change")
headphones:subscribe("headphone_jack_change", function(env) set_headphones(env.plugged == "1") end)
sbar.exec(jack, function(result)
  set_headphones(tonumber(result) == 1)
  sbar.exec("killall headphone_jack >/dev/null; " .. jack .. " headphone_jack_change")
end)
