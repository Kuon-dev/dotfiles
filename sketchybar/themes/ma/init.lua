-- 間 (ma): the empty space between things.
sbar = require("sketchybar")

sbar.begin_config()
require("themes.ma.defaults")
require("themes.ma.items.horizon") -- first, so it stays behind everything else
require("themes.ma.items.menu")
require("themes.ma.items.spaces")
require("themes.ma.items.clock")
require("themes.ma.items.battery")
require("themes.ma.items.volume")
require("themes.ma.items.network")
require("themes.ma.items.load")
require("themes.ma.stat").frame()
require("themes.ma.items.now_playing")
sbar.end_config()

sbar.event_loop()
