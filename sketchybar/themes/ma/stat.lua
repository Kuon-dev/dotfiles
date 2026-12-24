-- One status: a coloured icon, its number, and a level line under both.
-- All three turn red when it needs attention.
local style = require("themes.ma.style")

local M = {}

local icon_width, number_width, gap = 24, 38, 4
local line_inset = 5
local line_length = icon_width + number_width + gap - 2 * line_inset
local members = {}

-- Puts items inside the frame
function M.include(...)
  for _, item in ipairs({ ... }) do members[#members + 1] = item.name end
end

-- A thin line between this status and the one before it
function M.divider()
  if #members == 0 then return end
  M.include(sbar.add("item", "ma.divider." .. #members, {
    position = "right",
    width = 1,
    icon = { drawing = false },
    label = { drawing = false },
    background = { drawing = true, height = 14, color = style.ink(0.18) },
  }))
end

-- A line that takes no room, so it can lie under the status. It's added first,
-- which also keeps it behind the status for clicks.
local function level_line(name, color)
  return sbar.add("item", name, {
    position = "right",
    width = 0,
    y_offset = style.text_offset - 11,
    label = { drawing = false },
    icon = { string = "", width = 0, background = { drawing = true, height = 2, corner_radius = 1, color = color } },
  })
end

local function set_length(line, length, color)
  line:set({
    padding_right = line_inset + line_length - length,
    icon = { width = length, background = { color = color } },
  })
end

function M.add(name, icon, color)
  M.divider()
  set_length(level_line("ma." .. name .. ".track"), line_length, style.ink(0.15))
  local level = level_line("ma." .. name .. ".level", color)

  local item = sbar.add("item", "ma." .. name, {
    position = "right",
    padding_right = gap,
    icon = { string = icon, width = icon_width, align = "center", font = style.symbol(), color = color },
    label = { string = "–", width = number_width, align = "center", font = style.font(13.0) },
  })
  M.include(item)

  local last_text, last_color, last_length

  return {
    item = item,
    -- amount: 0 to 1
    set = function(text, amount, alarm)
      local now = alarm and style.red or color
      local length = math.floor(line_length * math.max(0, math.min(1, amount)) + 0.5)
      -- Every message makes the bar redraw, so only send what changed
      if now ~= last_color then
        item:set({
          icon = { color = now },
          label = { string = text, color = alarm and style.red or style.washi },
        })
      elseif text ~= last_text then
        item:set({ label = text })
      end
      if now ~= last_color or length ~= last_length then set_length(level, length, now) end
      last_text, last_color, last_length = text, now, length
    end,
    icon = function(symbol)
      if symbol ~= icon then item:set({ icon = symbol }) end
      icon = symbol
    end,
  }
end

function M.frame()
  sbar.add("bracket", "ma.frame", members, { background = style.frame })
end

return M
