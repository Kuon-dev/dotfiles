-- Dates and times in Japanese, with their readings.
local M = {}

local digits = { "一", "二", "三", "四", "五", "六", "七", "八", "九" }

-- 0 to 99 in kanji
function M.number(n)
  if n == 0 then return "〇" end
  local tens, ones = n // 10, n % 10
  local s = ""
  if tens > 0 then s = (tens > 1 and digits[tens] or "") .. "十" end
  return s .. (digits[ones] or "")
end

local month_readings = {
  "いちがつ", "にがつ", "さんがつ", "しがつ", "ごがつ", "ろくがつ",
  "しちがつ", "はちがつ", "くがつ", "じゅうがつ", "じゅういちがつ", "じゅうにがつ",
}

local day_readings = {
  "ついたち", "ふつか", "みっか", "よっか", "いつか",
  "むいか", "なのか", "ようか", "ここのか", "とおか",
  "じゅういちにち", "じゅうににち", "じゅうさんにち", "じゅうよっか", "じゅうごにち",
  "じゅうろくにち", "じゅうしちにち", "じゅうはちにち", "じゅうくにち", "はつか",
  "にじゅういちにち", "にじゅうににち", "にじゅうさんにち", "にじゅうよっか", "にじゅうごにち",
  "にじゅうろくにち", "にじゅうしちにち", "にじゅうはちにち", "にじゅうくにち", "さんじゅうにち",
  "さんじゅういちにち",
}

local weekdays = { "日", "月", "火", "水", "木", "金", "土" }
local weekday_readings = { "にち", "げつ", "か", "すい", "もく", "きん", "ど" }

local hour_readings = {
  [0] = "れいじ", "いちじ", "にじ", "さんじ", "よじ", "ごじ", "ろくじ", "しちじ", "はちじ", "くじ",
  "じゅうじ", "じゅういちじ", "じゅうにじ", "じゅうさんじ", "じゅうよじ", "じゅうごじ",
  "じゅうろくじ", "じゅうしちじ", "じゅうはちじ", "じゅうくじ", "にじゅうじ",
  "にじゅういちじ", "にじゅうにじ", "にじゅうさんじ",
}

local minute_ones = {
  "いっぷん", "にふん", "さんぷん", "よんぷん", "ごふん",
  "ろっぷん", "ななふん", "はっぷん", "きゅうふん",
}
local minute_tens = { "じゅう", "にじゅう", "さんじゅう", "よんじゅう", "ごじゅう" }
local minute_round = { "じゅっぷん", "にじゅっぷん", "さんじゅっぷん", "よんじゅっぷん", "ごじゅっぷん" }

local function minute_reading(m)
  if m == 0 then return "" end
  local tens, ones = m // 10, m % 10
  if ones == 0 then return minute_round[tens] end
  return (minute_tens[tens] or "") .. minute_ones[ones]
end

-- All of these take the table from os.date("*t")
function M.date(t)
  return M.number(t.month) .. "月" .. M.number(t.day) .. "日", weekdays[t.wday]
end

function M.date_reading(t)
  return month_readings[t.month] .. " " .. day_readings[t.day],
         weekday_readings[t.wday] .. "ようび"
end

function M.time(t)
  return M.number(t.hour) .. "時" .. (t.min > 0 and (M.number(t.min) .. "分") or "")
end

function M.time_reading(t)
  local minutes = minute_reading(t.min)
  return hour_readings[t.hour] .. (minutes ~= "" and (" " .. minutes) or "")
end

return M
