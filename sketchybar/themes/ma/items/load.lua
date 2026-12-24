-- Memory and processor. The processor's last four minutes rise from the horizon
-- as a mountain ridge in the same colour. Click for Activity Monitor.
local style = require("themes.ma.style")
local stat = require("themes.ma.stat")
local icons = require("themes.ma.icons")

local providers = "$CONFIG_DIR/helpers/event_providers"
sbar.exec("killall cpu_load >/dev/null; " .. providers .. "/cpu_load/bin/cpu_load cpu_update 2.0")
sbar.exec("killall memory_load >/dev/null; " .. providers .. "/memory_load/bin/memory_load memory_update 2.0")

local function open_monitor() sbar.exec("open -a 'Activity Monitor'") end

local function watch(name, icon, color, event, field)
  local widget = stat.add(name, icon, color)
  local alarm, average = false, nil
  widget.item:subscribe(event, function(env)
    local load = tonumber(env[field])
    if not load then return end
    -- Red means it has stayed high for a while, not one busy moment
    average = (average or 0) * 0.85 + load * 0.15
    alarm = average >= (alarm and 75 or 90)
    widget.set(math.floor(load) .. "%", load / 100, alarm)
  end)
  widget.item:subscribe("mouse.clicked", open_monitor)
end

watch("memory", icons.memory, style.fuji, "memory_update", "used_percent")
watch("cpu", icons.cpu, style.yamabuki, "cpu_update", "total_load")

local height = 24
local ridge = sbar.add("graph", "ma.ridge", 60, {
  position = "right",
  padding_right = 8,
  -- Puts the foot of the graph on the horizon line
  y_offset = style.horizon_offset + height // 2 - 1,
  icon = { drawing = false },
  label = { drawing = false },
  graph = { color = style.yamabuki, fill_color = style.fade(style.yamabuki, 0.25), line_width = 1.0 },
  background = { drawing = true, height = height, color = style.clear, border_width = 0 },
})

-- Smoothed, so it reads as a ridge and not as noise. The number stays exact.
local smooth, skip = 0, false
ridge:subscribe("cpu_update", function(env)
  local load = tonumber(env.total_load)
  if not load then return end
  smooth = smooth * 0.65 + load * 0.35
  -- Every second reading is enough for a slow-moving ridge
  skip = not skip
  if not skip then ridge:push({ smooth / 100 }) end
end)
ridge:subscribe("mouse.clicked", open_monitor)
