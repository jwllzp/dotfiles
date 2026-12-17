-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 2
local omarchy_monitor_scale = 2

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })

-- Keep outputs turned off by scripts/monitors.sh (SUPER + P) off across reloads.
-- Only while another monitor is on, so a cold boot or stale state never leaves no screen.
local state_home = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
local state = io.open(state_home .. "/hypr/disabled-monitors")
if state then
	local disabled = {}
	for name in state:lines() do
		if name ~= "" then
			disabled[name] = true
		end
	end
	state:close()

	local other_on = false
	for _, monitor in ipairs(hl.get_monitors()) do
		if not disabled[monitor.name] then
			other_on = true
		end
	end

	if other_on then
		for name in pairs(disabled) do
			hl.monitor({ output = name, disabled = true })
		end
	end
end

-- Configure a specific monitor.
-- hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "0x0", scale = 1 })

-- Portrait/rotated secondary monitor (transform: 1 = 90°, 3 = 270°).
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, transform = 1 })
