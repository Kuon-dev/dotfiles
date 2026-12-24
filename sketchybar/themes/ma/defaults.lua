local style = require("themes.ma.style")

sbar.bar({
  topmost = "window",
  height = style.height,
  color = style.clear,
  padding_left = 16,
  padding_right = 16,
  notch_width = 220,
})

sbar.default({
  updates = "when_shown",
  y_offset = style.text_offset,
  padding_left = 0,
  padding_right = 0,
  icon = {
    font = style.font(14.0),
    color = style.washi,
    padding_left = 0,
    padding_right = 0,
  },
  label = {
    font = style.font(13.0),
    color = style.washi,
    padding_left = 0,
    padding_right = 0,
  },
  popup = {
    background = {
      color = style.sumi,
      corner_radius = 4,
      border_width = 0,
      shadow = { drawing = true },
    },
    blur_radius = 30,
    height = 1, -- let each row set its own height
  },
  scroll_texts = true,
})
