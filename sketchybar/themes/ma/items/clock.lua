-- The time, largest on the bar, with the date beside it. Click for how to read
-- both in Japanese.
local style = require("themes.ma.style")
local japanese = require("themes.ma.japanese")
local popup = require("themes.ma.popup")

local clock = sbar.add("item", "ma.clock", {
  position = "right",
  update_freq = 5,
  icon = { drawing = false },
  label = { font = style.font(21.0), width = 63, align = "right", padding_right = 2 },
  popup = { align = "right" },
})

-- Two lines that end at the same edge, so the first one takes no width
local date = sbar.add("item", "ma.date", {
  position = "right",
  width = 0,
  y_offset = style.text_offset + 7,
  padding_right = 8,
  icon = { drawing = false },
  label = { font = style.font(12.0), padding_right = 2 },
})
local weekday = sbar.add("item", "ma.weekday", {
  position = "right",
  y_offset = style.text_offset - 7,
  padding_left = 14,
  padding_right = 8,
  icon = { drawing = false },
  label = { font = style.caption(), color = style.ink(0.75), width = 58, align = "right", padding_right = 2 },
})

popup.space(clock.name)
local date_kanji = popup.line(clock.name, 17.0, 1)
local date_reading = popup.line(clock.name, 12.0, 0.65, true)
popup.space(clock.name)
local time_kanji = popup.line(clock.name, 17.0, 1)
local time_reading = popup.line(clock.name, 12.0, 0.65, true)
popup.space(clock.name)

local shown_minute, shown_day

local function update()
  local now = os.time()
  local t = os.date("*t", now)

  if t.min ~= shown_minute then
    shown_minute = t.min
    clock:set({ label = os.date("%H:%M", now) })
    time_kanji:set({ label = japanese.time(t) })
    time_reading:set({ label = japanese.time_reading(t) })
  end

  if t.yday ~= shown_day then
    shown_day = t.yday
    local day, name = japanese.date(t)
    local day_reading, name_reading = japanese.date_reading(t)
    date:set({ label = t.month .. "月" .. t.day .. "日" })
    weekday:set({ label = name .. "曜日" })
    date_kanji:set({ label = day .. "　" .. name .. "曜日" })
    date_reading:set({ label = day_reading .. "　" .. name_reading })
  end
end

clock:subscribe({ "routine", "forced", "system_woke" }, update)
update()

clock:subscribe("mouse.clicked", function() popup.toggle(clock) end)
popup.close_on_leave(clock)
