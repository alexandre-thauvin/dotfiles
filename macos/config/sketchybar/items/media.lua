local icons = require("icons")
local colors = require("colors")

-- Spotify-only now-playing item.
--
-- SketchyBar's built-in media_change event has been dead since macOS 15.4
-- (Apple now only answers MediaRemote now-playing queries for com.apple.*
-- processes; FelixKratz/SketchyBar#708). Instead we listen to Spotify's own
-- distributed notification, which carries the track name, artist, state and
-- URI, and fetch the cover through karabiner/spotify.sh (shared with the
-- Karabiner media-key rule, which outlives this bar).

local SPOTIFY = os.getenv("HOME") .. "/.config/karabiner/spotify.sh"

sbar.add("event", "spotify_change", "com.spotify.client.PlaybackStateChanged")

local media_cover = sbar.add("item", "media.cover", {
  position = "right",
  background = {
    image = { string = "", scale = 0.45, corner_radius = 4 },
    color = colors.transparent,
  },
  label = { drawing = false },
  icon = { drawing = false },
  drawing = false,
  updates = true,
  popup = {
    align = "center",
    horizontal = true,
  }
})

local media_artist = sbar.add("item", "media.artist", {
  position = "right",
  drawing = false,
  padding_left = 3,
  padding_right = 0,
  width = 0,
  icon = { drawing = false },
  label = {
    width = 0,
    font = { size = 9 },
    color = colors.with_alpha(colors.white, 0.6),
    max_chars = 18,
    y_offset = 6,
  },
})

local media_title = sbar.add("item", "media.title", {
  position = "right",
  drawing = false,
  padding_left = 3,
  padding_right = 0,
  icon = { drawing = false },
  label = {
    font = { size = 11 },
    width = 0,
    max_chars = 16,
    y_offset = -5,
  },
})

for _, button in ipairs({
  { icon = icons.media.back,       action = "previous" },
  { icon = icons.media.play_pause, action = "playpause" },
  { icon = icons.media.forward,    action = "next" },
}) do
  sbar.add("item", {
    position = "popup." .. media_cover.name,
    icon = { string = button.icon },
    label = { drawing = false },
    click_script = "'" .. SPOTIFY .. "' " .. button.action,
  })
end

local interrupt = 0
local function animate_detail(detail)
  if (not detail) then interrupt = interrupt - 1 end
  if interrupt > 0 and (not detail) then return end

  sbar.animate("tanh", 30, function()
    media_artist:set({ label = { width = detail and "dynamic" or 0 } })
    media_title:set({ label = { width = detail and "dynamic" or 0 } })
  end)
end

local current_track
local function show(state, title, artist, track_id)
  local playing = (state or ""):lower() == "playing"
  media_artist:set({ drawing = playing, label = artist or "" })
  media_title:set({ drawing = playing, label = title or "" })
  media_cover:set({ drawing = playing })

  if not playing then
    media_cover:set({ popup = { drawing = false } })
    return
  end

  if track_id and track_id ~= current_track then
    current_track = track_id
    sbar.exec("'" .. SPOTIFY .. "' artwork '" .. track_id .. "'", function(path, code)
      if code == 0 and type(path) == "string" and path ~= "" then
        media_cover:set({ background = { image = { string = path } } })
      end
    end)
  end

  animate_detail(true)
  interrupt = interrupt + 1
  sbar.delay(5, animate_detail)
end

media_cover:subscribe("spotify_change", function(env)
  local info = env.INFO
  if type(info) ~= "table" then return end
  show(info["Player State"], info["Name"], info["Artist"], info["Track ID"])
end)

-- On (re)load nothing has fired yet, so ask Spotify once for its current state.
sbar.exec("'" .. SPOTIFY .. "' state", function(info)
  if type(info) == "table" then show(info.state, info.name, info.artist, info.id) end
end)

media_cover:subscribe("mouse.entered", function(env)
  interrupt = interrupt + 1
  animate_detail(true)
end)

media_cover:subscribe("mouse.exited", function(env)
  animate_detail(false)
end)

media_cover:subscribe("mouse.clicked", function(env)
  media_cover:set({ popup = { drawing = "toggle" }})
end)

media_title:subscribe("mouse.exited.global", function(env)
  media_cover:set({ popup = { drawing = false }})
end)
