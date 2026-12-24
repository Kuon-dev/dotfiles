-- The song that's playing, around the camera: cover and title on the left,
-- controls and time on the right, progress on the horizon below. The colour
-- comes from the cover. Gone when nothing plays.
local style = require("themes.ma.style")
local icons = require("themes.ma.icons")
local text = require("themes.ma.text")
local cover_color = require("themes.ma.cover").color
local horizon = require("themes.ma.items.horizon")

local script = "$CONFIG_DIR/themes/ma/now_playing.sh"
local title_size, artist_size = 12.0, 10.0
local max_text = 250
local hide_after = 10 * 60 -- a paused song leaves after this long

-- Left of the camera; the first one added sits closest to it
local cover = sbar.add("item", "song.cover", {
  position = "q",
  drawing = false,
  padding_right = 10,
  icon = {
    string = "",
    width = 22,
    background = { drawing = true, color = style.clear, image = { scale = 0.5, corner_radius = 4 } },
  },
  label = { drawing = false },
})
-- Two lines that end at the same edge, so the first one takes no width
local title = sbar.add("item", "song.title", {
  position = "q",
  drawing = false,
  width = 0,
  y_offset = style.text_offset + 6,
  padding_right = 10,
  icon = { drawing = false },
  label = { font = style.font(title_size), padding_right = 2 },
})
local artist = sbar.add("item", "song.artist", {
  position = "q",
  drawing = false,
  y_offset = style.text_offset - 7,
  padding_right = 10,
  icon = { drawing = false },
  label = { font = style.caption(artist_size), color = style.ink(0.75), align = "right", padding_right = 2 },
})

-- Right of the camera
local function button(name, icon, size)
  return sbar.add("item", "song." .. name, {
    position = "e",
    drawing = false,
    padding_left = name == "previous" and 8 or 0,
    icon = { string = icon, width = 28, align = "center", font = style.symbol(size) },
    label = { drawing = false },
  })
end
local previous = button("previous", icons.previous, 11.0)
local play = button("play", icons.play, 15.0)
local next_song = button("next", icons.next, 11.0)
local time = sbar.add("item", "song.time", {
  position = "e",
  drawing = false,
  padding_left = 6,
  icon = { drawing = false },
  label = { font = style.caption(artist_size), color = style.ink(0.85), align = "right", padding_right = 10 },
})

local parts = { artist, title, cover, previous, play, next_song, time }
local frame = sbar.add("bracket", "song.frame",
  { artist.name, cover.name, previous.name, play.name, next_song.name, time.name },
  { drawing = false, background = style.frame })

local song -- nil when there's nothing to show
local color = style.washi
local shown = false
local timer = sbar.add("item", { drawing = false, updates = true, update_freq = 0 })

local function clock(seconds)
  seconds = math.max(0, math.floor(seconds))
  if seconds >= 3600 then
    return string.format("%d:%02d:%02d", seconds // 3600, seconds // 60 % 60, seconds % 60)
  end
  return string.format("%d:%02d", seconds // 60, seconds % 60)
end

local function position()
  local p = song.position + (song.playing and os.time() - song.at or 0)
  return song.length and math.min(p, song.length) or p
end

local function render_time()
  local now = position()
  time:set({ label = clock(now) .. (song.length and (" / " .. clock(song.length)) or "") })
  horizon.set_progress(song.length and now / song.length or 0, song.playing and color or style.dim(color))
end

local function render_state()
  play:set({ icon = { string = song.playing and icons.pause or icons.play, color = color } })
  previous:set({ icon = { color = style.ink(song.can.PreviousTrack and 0.9 or 0.3) } })
  next_song:set({ icon = { color = style.ink(song.can.NextTrack and 0.9 or 0.3) } })
  title:set({ label = { color = style.ink(song.playing and 1 or 0.6) } })
  timer:set({ update_freq = song.playing and 1 or 30 })
  render_time()
end

-- Where the section ends up on each display, for the progress line
local function measure()
  sbar.delay(0.2, function()
    if not song then return end
    local left = sbar.query(artist.name).bounding_rects or {}
    local cover_at = sbar.query(cover.name).bounding_rects or {}
    local right = sbar.query(time.name).bounding_rects or {}
    local stretches = {}
    for _, display in ipairs(sbar.query("displays") or {}) do
      local number = tonumber(display["arrangement-id"])
      local key = "display-" .. number
      local from, to = left[key] or cover_at[key], right[key]
      if from and to then
        local x = tonumber(display.frame.x)
        stretches[number] = {
          from = math.floor(from.origin[1] - x),
          to = math.floor(to.origin[1] + to.size[1] - x),
        }
      end
    end
    horizon.set_song(stretches)
    render_time()
  end)
end

-- How much room the workspaces, app name or menus leave for the title
local function room()
  local cover_left, used
  local function rect(name)
    local info = sbar.query(name)
    if type(info) ~= "table" or info.geometry.drawing ~= "on" then return end
    local _, r = next(info.bounding_rects or {})
    return r
  end
  local c, l = rect(cover.name), rect("menu.back") or rect("front_app")
  if not c or not l then return max_text end
  cover_left, used = c.origin[1], l.origin[1] + l.size[1]
  return math.min(max_text, math.floor(cover_left - used - 50))
end

local fitted
local function fit()
  if not song then return end
  local max = room()
  local key = song.key .. "|" .. max
  if key == fitted then return end
  fitted = key

  local visible = max >= 60
  local top, top_width = text.fit(song.title, "mincho", title_size, max)
  local bottom, bottom_width = text.fit(song.artist, "sans", artist_size, max)
  -- Room for the longest this time gets, so nothing moves while it counts
  local longest = song.length and (clock(song.length) .. " / " .. clock(song.length)) or "0:00:00"
  time:set({ label = { width = text.width(longest, "sans", artist_size) + 12 } })
  title:set({ drawing = visible, label = top })
  artist:set({
    drawing = visible,
    label = { string = bottom, width = math.max(top_width, bottom_width) + 14 },
  })
  measure()
end

local function hide()
  song, fitted = nil, nil
  timer:set({ update_freq = 0 })
  if not shown then return end
  shown = false
  for _, part in ipairs(parts) do part:set({ drawing = false }) end
  frame:set({ drawing = false })
  horizon.set_song({})
end

local function load_cover(key, tries)
  sbar.exec(script .. " cover", function(path)
    if not song or song.key ~= key then return end
    path = tostring(path or ""):gsub("%s+$", "")
    if path ~= "" then
      color = cover_color()
      cover:set({ icon = { background = { image = { string = path, scale = 0.5 } } } })
    else
      -- No cover (yet): show the player's icon, and look again in case it's late
      color = style.washi
      if song.app then
        cover:set({ icon = { background = { image = { string = "app." .. song.app, scale = 0.65 } } } })
      end
      if tries > 0 then sbar.delay(2, function() load_cover(key, tries - 1) end) end
    end
    render_state()
  end)
end

local function refresh()
  sbar.exec(script .. " get", function(t)
    if type(t) ~= "table" or not t.title or t.title == "" then return hide() end
    local playing = t.playing == true
    local new = {
      title = t.title,
      artist = (t.artist and t.artist ~= "") and t.artist or (t.album or ""),
      app = t.parentApplicationBundleIdentifier or t.bundleIdentifier,
      playing = playing,
      position = tonumber(t.elapsedTimeNow or t.elapsedTime) or 0,
      length = tonumber(t.duration),
      at = os.time(),
      can = {},
    }
    if new.length and new.length <= 0 then new.length = nil end
    for _, command in ipairs(t.supportedCommands or {}) do
      if command.name then new.can[command.name] = command.enabled end
    end
    new.key = new.title .. "|" .. new.artist .. "|" .. (t.album or "")
    new.paused_at = not playing and (song and song.key == new.key and song.paused_at or os.time()) or nil

    -- A song that was already paused when we first see it isn't worth showing
    if not song and not playing then return end

    local changed = not song or song.key ~= new.key
    song = new
    if not shown then
      shown = true
      for _, part in ipairs(parts) do part:set({ drawing = true }) end
      frame:set({ drawing = true })
    end
    if changed then
      load_cover(song.key, 2)
      -- Wait until the cover has its place, then see how much room is left
      sbar.delay(0.1, fit)
    end
    render_state()
  end)
end

timer:subscribe("routine", function()
  if not song then return end
  if song.playing then
    render_time()
  elseif os.time() - song.paused_at > hide_after then
    hide()
  end
end)

sbar.add("event", "ma_now_playing")
timer:subscribe({ "ma_now_playing", "system_woke" }, refresh)
timer:subscribe({ "front_app_switched", "space_windows_change", "ma_toggle_menus" }, function()
  if song then sbar.delay(0.4, fit) end
end)

local function control(item, command, name)
  item:subscribe("mouse.clicked", function()
    if not song or not (name == "TogglePlayPause" or song.can[name]) then return end
    sbar.exec("media-control " .. command)
    if name == "TogglePlayPause" then
      -- Answer the click right away; the player confirms a moment later
      song.position, song.at = position(), os.time()
      song.playing = not song.playing
      song.paused_at = not song.playing and os.time() or nil
      render_state()
    end
  end)
end
control(previous, "previous-track", "PreviousTrack")
control(play, "toggle-play-pause", "TogglePlayPause")
control(next_song, "next-track", "NextTrack")

for _, item in ipairs({ cover, title, artist, time }) do
  item:subscribe("mouse.clicked", function() sbar.exec(script .. " open") end)
end

-- In the background, because the bar stops any script it started itself after a
-- minute, and then no new song would show up
sbar.exec(script .. " watch </dev/null >/dev/null 2>&1 &")
refresh()
