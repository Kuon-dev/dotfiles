-- Rows for the popups, all built the same way.
local style = require("themes.ma.style")

local M = {}

function M.space(parent, height)
  sbar.add("item", {
    position = "popup." .. parent, width = 10, y_offset = 0,
    background = { drawing = true, color = style.clear, height = height or 8 },
  })
end

-- One line of text
function M.line(parent, size, strength, light)
  return sbar.add("item", {
    position = "popup." .. parent,
    y_offset = 0,
    padding_left = 18,
    padding_right = 18,
    icon = { drawing = false },
    label = { font = style.font(size, light), color = style.ink(strength) },
    background = { drawing = true, color = style.clear, height = math.floor(size * 1.75) },
  })
end

-- A name on the left and a value on the right
function M.pair(parent, name, width)
  return sbar.add("item", {
    position = "popup." .. parent,
    y_offset = 0,
    padding_left = 18,
    padding_right = 18,
    icon = { string = name, width = width * 0.35, font = style.font(12.0, true), color = style.ink(0.55) },
    label = { string = "…", width = width * 0.65, align = "right", font = style.font(12.0), max_chars = 24 },
    background = { drawing = true, color = style.clear, height = 24 },
  })
end

-- Open on click, close when the mouse leaves
function M.toggle(item, on_open)
  local open = item:query().popup.drawing == "on"
  item:set({ popup = { drawing = not open } })
  if not open and on_open then on_open() end
end

function M.close_on_leave(item)
  item:subscribe("mouse.exited.global", function()
    item:set({ popup = { drawing = false } })
  end)
end

return M
