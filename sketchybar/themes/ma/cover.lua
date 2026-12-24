-- Picks one lively colour out of an album cover.
local style = require("themes.ma.style")

local M = {}

local function to_hsl(r, g, b)
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local l, d = (max + min) / 2, max - min
  if d == 0 then return 0, 0, l end
  local s = d / (1 - math.abs(2 * l - 1))
  local h
  if max == r then h = ((g - b) / d) % 6 elseif max == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
  return h / 6, s, l
end

local function from_hsl(h, s, l)
  local c = (1 - math.abs(2 * l - 1)) * s
  local x = c * (1 - math.abs((h * 6) % 2 - 1))
  local m = l - c / 2
  local part = math.floor(h * 6) % 6
  local rgb = ({ [0] = { c, x, 0 }, { x, c, 0 }, { 0, c, x }, { 0, x, c }, { x, 0, c }, { c, 0, x } })[part]
  local function byte(v) return math.floor((v + m) * 255 + 0.5) end
  return 0xff000000 | (byte(rgb[1]) << 16) | (byte(rgb[2]) << 8) | byte(rgb[3])
end

-- Reads the tiny 8 x 8 version that now_playing.sh saves
function M.color()
  local file = io.open(os.getenv("HOME") .. "/.cache/sketchybar-ma/colors.bmp", "rb")
  if not file then return style.washi end
  local data = file:read("a")
  file:close()
  if #data < 54 or data:sub(1, 2) ~= "BM" then return style.washi end

  local start, width, height = string.unpack("<I4", data, 11), string.unpack("<i4i4", data, 19)
  local bytes = string.unpack("<I2", data, 29) // 8
  if bytes < 3 then return style.washi end
  height = math.abs(height)
  local row = (width * bytes + 3) // 4 * 4

  local best, best_h, best_s = 0, nil, nil
  for y = 0, height - 1 do
    for x = 0, width - 1 do
      local at = start + y * row + x * bytes + 1
      local b, g, r = data:byte(at, at + 2)
      if r then
        local h, s, l = to_hsl(r / 255, g / 255, b / 255)
        -- Strong colours count most, near-black and near-white hardly at all
        local score = s * (1 - math.abs(2 * l - 1))
        if score > best then best, best_h, best_s = score, h, s end
      end
    end
  end
  if best < 0.12 then return style.washi end -- a black and white cover
  -- Light enough to read on the dark sky
  return from_hsl(best_h, math.max(0.5, math.min(0.85, best_s)), 0.72)
end

return M
