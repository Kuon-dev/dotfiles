return {
  -- Tokyo Night Colors (https://github.com/folke/tokyonight.nvim)
  black = 0xff1a1b26,      -- bg (Tokyo Night Background)
  white = 0xffc0caf5,      -- fg (Tokyo Night Foreground)
  red = 0xfff7768e,        -- red
  green = 0xff9ece6a,      -- green
  blue = 0xff7aa2f7,        -- blue
  yellow = 0xffe0af68,      -- yellow
  orange = 0xffff9e64,      -- orange
  magenta = 0xffbb9af7,    -- magenta / purple
  grey = 0xff565f89,        -- comment / grey
  transparent = 0x00000000,
  bar = {
    -- Light purple background with lower opacity (80 alpha instead of f0)
    bg = 0x80bb9af7,
    -- Lighter purple border to match
    border = 0xffbb9af7,
  },
  popup = {
    -- Original used Nord1 (0xff3b4252) with c0 alpha
    -- Using Tokyo Night lighter bg (bg_highlight: 0xff292e42) with c0 alpha
    -- Alternative: use main bg 0xc01a1b26
    bg = 0xc0292e42,
    -- Original used Nord3 (0xff4c566a)
    -- Using Tokyo Night comment/grey (0xff565f89) or border (0xff1f2335)
    border = 0xff565f89
  },
  -- Using variations of Tokyo Night background shades
  bg1 = 0xff1f2335,        -- border / bg_dark (Slightly darker/different bg)
  bg2 = 0xff292e42,        -- bg_highlight (Lighter bg shade)
  -- Keeping the alpha function unchanged
  with_alpha = function(color, alpha)
    if alpha > 1.0 or alpha < 0.0 then return color end
    return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
  end,
}
