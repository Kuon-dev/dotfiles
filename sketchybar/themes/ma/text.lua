-- Fits text into a given width. SketchyBar can only cut text by number of
-- letters, which doesn't work for mixed Latin and Japanese.
local M = {}

-- Widths of the characters from space to ~, in thousandths of the font size
local widths = {
  mincho = {
    333, 328, 379, 685, 640, 863, 819, 207, 320, 320, 402, 685, 320, 339, 320, 394, 614, 614, 614,
    614, 614, 614, 614, 614, 614, 614, 320, 320, 500, 685, 500, 626, 875, 787, 704, 741, 797, 660,
    624, 785, 833, 389, 507, 758, 614, 975, 805, 815, 653, 815, 726, 594, 698, 791, 782, 1050, 752,
    759, 667, 320, 394, 320, 500, 500, 500, 575, 629, 544, 626, 560, 361, 548, 666, 333, 325, 607,
    335, 971, 663, 606, 633, 629, 455, 474, 368, 627, 594, 834, 572, 589, 508, 320, 500, 320, 500,
  },
  sans = {
    333, 330, 387, 694, 687, 913, 835, 211, 386, 386, 367, 673, 259, 390, 259, 501, 690, 690, 690,
    690, 690, 690, 690, 690, 690, 690, 259, 259, 528, 673, 528, 598, 924, 784, 737, 777, 786, 668,
    627, 775, 806, 275, 557, 752, 626, 970, 800, 820, 691, 820, 754, 696, 682, 806, 757, 1037, 775,
    730, 691, 381, 501, 381, 566, 503, 500, 611, 682, 606, 682, 617, 453, 671, 651, 258, 291, 620,
    255, 978, 651, 651, 683, 682, 465, 570, 417, 651, 589, 818, 584, 598, 523, 385, 404, 385, 582,
  },
}

local function width_of(code, font)
  if code >= 0x20 and code < 0x7f then return widths[font][code - 0x1f] end
  return code < 0x2e80 and 650 or 1000 -- accented Latin, or a full-width character
end

function M.width(text, font, size)
  local sum = 0
  for _, code in utf8.codes(text, true) do sum = sum + width_of(code, font) end
  return math.ceil(sum * size / 1000)
end

-- Returns the text, cut with … if needed, and its width
function M.fit(text, font, size, max)
  if not utf8.len(text) then return "", 0 end
  local full = M.width(text, font, size)
  if full <= max then return text, full end
  local room, sum, out = max * 1000 / size - 1000, 0, {}
  for _, code in utf8.codes(text, true) do
    sum = sum + width_of(code, font)
    if sum > room then break end
    out[#out + 1] = utf8.char(code)
  end
  local cut = table.concat(out):gsub("%s+$", "") .. "…"
  return cut, math.min(max, M.width(cut, font, size) + math.ceil(size * 0.4))
end

return M
