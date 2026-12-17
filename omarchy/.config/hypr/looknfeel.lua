-- Change the default Omarchy look'n'feel.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- hl.config({
--   general = {
--     -- No gaps between windows or borders.
--     gaps_in = 0,
--     gaps_out = 0,
--     border_size = 0,
--
--     -- Change to niri-like side-scrolling layout.
--     layout = "scrolling",
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- hl.config({
--   decoration = {
--     -- Use round window corners.
--     rounding = 8,
--
--     -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
--     dim_inactive = true,
--     dim_strength = 0.15,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })

hl.config({
	general = {
		-- gaps_in = 0,
		-- gaps_out = 0,
		border_size = 0,
	},
	decoration = {
		rounding = 10,
		rounding_power = 2,
		shadow = { enabled = false },
		blur = { enabled = false },
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		fullscreen_opacity = 1.0,
		dim_inactive = false,
	},
	layout = {
		single_window_aspect_ratio_tolerance = 0,
	},
	animations = { enabled = false },
})

local external_only_aspect_ratio = { 3, 4 }
local default_aspect_ratio = { 1, 0.9 }

local function is_internal(monitor)
	return monitor.name:match("^eDP") or monitor.name:match("^LVDS") or monitor.name:match("^DSI")
end

local function apply_aspect_ratio()
	local active = {}
	for _, monitor in ipairs(hl.get_monitors()) do
		if not monitor.is_mirror then
			active[#active + 1] = monitor
		end
	end

	local external_only = #active == 1 and not is_internal(active[1])
	local ratio = external_only and external_only_aspect_ratio or default_aspect_ratio
	hl.config({ layout = { single_window_aspect_ratio = ratio } })
end

local function schedule_aspect_ratio()
	hl.timer(apply_aspect_ratio, { type = "oneshot", timeout = 100 })
end

apply_aspect_ratio()
hl.on("config.reloaded", schedule_aspect_ratio)
hl.on("monitor.added", schedule_aspect_ratio)
hl.on("monitor.removed", schedule_aspect_ratio)
hl.on("monitor.layout_changed", schedule_aspect_ratio)

hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_SIZE", "20")

o.window({ tag = "transparent-window" }, { opacity = "1 1" })
