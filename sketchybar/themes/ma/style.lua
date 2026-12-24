-- Washi paper and sumi ink, with one traditional colour per status. Red is
-- kept for the current workspace, the sun, and anything that needs attention.
local M = {
  washi = 0xfff5f0e6,
  sumi = 0xf0171922,
  red = 0xffdb4030,
  clear = 0x00000000,

  yamabuki = 0xfff2b84b, -- processor
  fuji = 0xffb9a5e6,     -- memory
  asagi = 0xff6cc5cf,    -- network
  sakura = 0xfff2a7b8,   -- volume
  wakatake = 0xff8fd19e, -- battery
}

-- A colour at a given strength, 0 to 1
function M.fade(color, strength)
  return (color & 0x00ffffff) | (math.floor(strength * 255) << 24)
end
function M.ink(strength) return M.fade(M.washi, strength) end

-- A dim, solid version of a colour, for tracks that must cover what's behind
function M.dim(color)
  local function mix(shift, dark) return (((color >> shift) & 0xff) * 35 + dark * 65) // 100 << shift end
  return 0xff000000 | mix(16, 0x17) | mix(8, 0x19) | mix(0, 0x2e)
end

-- The thin frame around a group
M.frame = {
  drawing = true,
  color = 0x73171922,
  border_color = M.ink(0.22),
  border_width = 1,
  corner_radius = 6,
  height = 28,
}

function M.symbol(size)
  return { family = "SF Pro", style = "Medium", size = size or 13.0 }
end

-- Bar height and the horizon line under it. The text sits level with the
-- notch (38 high) and the horizon runs just below it.
M.height = 44
M.text_offset = 3
M.horizon_offset = -19

function M.font(size, light)
  return { family = "Hiragino Mincho ProN", style = light and "W3" or "W6", size = size }
end

-- Small captions are sans: Mincho's thin strokes disappear at this size
function M.caption(size)
  return { family = "Hiragino Sans", style = "W5", size = size or 10.0 }
end

return M
