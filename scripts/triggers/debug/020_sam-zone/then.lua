local GROUP_DEBUG = "Debug-SAMZone"
local UNIT_DEBUG = GROUP_DEBUG.."-1"

-- eliminate threats
killGroup("SAM1")

-- impersonate player
GROUP_PLAYER = GROUP_DEBUG
UNIT_PLAYER = UNIT_DEBUG

log("Debugging SAM zone scenario")
