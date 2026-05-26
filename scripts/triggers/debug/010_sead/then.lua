local GROUP_DEBUG = "Debug-Sead"
local UNIT_DEBUG = GROUP_DEBUG.."-1"

-- eliminate threats
killGroup("SAM-0-RPG")
killGroup("SAM-0-Infantry")

-- impersonate player
GROUP_PLAYER = GROUP_DEBUG
UNIT_PLAYER = UNIT_DEBUG

-- clone and impersonate escort
local newGroupName = "Debug-Escort"
cloneGroup(GROUP_ESCORT, {
  newGroupName = newGroupName,
  nextWaypointName = "debug-sead"
})

GROUP_ESCORT = newGroupName
UNIT_ESCORT = newGroupName.."-1"

-- set up necessary flags
setFlagOn(FLAG_PLAYER_UNDER_ESCORT)

log("Debugging sead scenario")
