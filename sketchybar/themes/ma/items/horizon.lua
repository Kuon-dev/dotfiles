-- The horizon: a hairline under the bar. The left edge is midnight, the notch
-- is noon, the right edge is midnight again. A red sun travels along it by
-- day and a white moon by night. While a song plays, its progress is drawn on
-- the stretch under it.
local style = require("themes.ma.style")

local margin = 16
local sun_size = 6

local function strip(name, display, height, color, radius)
  return sbar.add("item", name, {
    position = "left",
    display = display,
    width = 0, -- takes no room, so the other items ignore it
    y_offset = style.horizon_offset,
    label = { drawing = false },
    icon = {
      string = "",
      width = 0,
      background = { drawing = true, height = height, color = color, corner_radius = radius or 0 },
    },
  })
end

local M = {}
local started = false
local lines = {} -- one set per display, made when the display shows up

local function add_lines(display)
  local line = {
    whole = strip("horizon.whole." .. display, display, 1, style.ink(0.22)),
    past = strip("horizon.past." .. display, display, 1, style.ink(0.45)),
    song = strip("horizon.song." .. display, display, 2, style.clear, 1),
    played = strip("horizon.played." .. display, display, 2, style.clear, 1),
    sun = strip("horizon.sun." .. display, display, sun_size, style.red, sun_size // 2),
  }
  -- A display plugged in later: move its lines behind everything else, or they
  -- would catch the clicks
  if started then
    local command = "sketchybar"
    for _, part in ipairs({ "whole", "past", "song", "played", "sun" }) do
      command = command .. " --move horizon." .. part .. "." .. display .. " before ma.apple"
    end
    sbar.exec(command)
  end
  lines[display] = line
  return line
end

local function update()
  local t = os.date("*t")
  local day = (t.hour * 60 + t.min) / 1440
  local daytime = t.hour >= 6 and t.hour < 18

  for _, display in ipairs(sbar.query("displays") or {}) do
    local number = tonumber(display["arrangement-id"])
    local line = lines[number] or add_lines(number)
    local width = math.floor(tonumber(display.frame.w)) - 2 * margin
    local x = math.floor(day * (width - sun_size))
    line.whole:set({ icon = { width = width } })
    line.past:set({ icon = { width = x } })
    -- Next to a song's progress the sun would look like its position
    local song = line.stretch
    local hidden = song and x + margin + sun_size > song.from and x + margin < song.to
    line.sun:set({
      drawing = not hidden,
      padding_left = x,
      icon = { width = sun_size, background = { color = daytime and style.red or style.washi } },
    })
  end
end

local clock = sbar.add("item", { drawing = false, updates = true, update_freq = 30 })
clock:subscribe({ "routine", "forced", "system_woke", "display_change" }, update)
update()
started = true

-- stretches: where the song is drawn on each display, { [display] = { from, to } }.
-- An empty table takes the song away.
function M.set_song(stretches)
  for display, line in pairs(lines) do
    local stretch = stretches[display]
    line.stretch, line.length = stretch, nil
    line.song:set({
      padding_left = stretch and stretch.from - margin or 0,
      icon = { width = stretch and stretch.to - stretch.from or 0 },
    })
    line.played:set({ padding_left = stretch and stretch.from - margin or 0, icon = { width = 0 } })
  end
  update()
end

-- fraction: 0 to 1
function M.set_progress(fraction, color)
  for _, line in pairs(lines) do
    if line.stretch then
      local length = math.floor((line.stretch.to - line.stretch.from) * math.max(0, math.min(1, fraction)))
      -- Move in steps of 4: smaller ones can't be seen, but cost a redraw each
      if not line.length or math.abs(length - line.length) >= 4 or color ~= line.color then
        if color ~= line.color then
          line.song:set({ icon = { background = { color = style.dim(color) } } })
        end
        line.length, line.color = length, color
        line.played:set({ icon = { width = length, background = { color = color } } })
      end
    end
  end
end

return M
