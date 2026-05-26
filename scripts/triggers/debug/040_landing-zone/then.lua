-- impersonate player
GROUP_PLAYER = "Debug-LZ"
UNIT_PLAYER = "Debug-LZ-1"

local newGroupName = "Debug-Escort-1"
cloneGroup(GROUP_ESCORT, {
    newGroupName = newGroupName,
    spawnZoneName = newGroupName.."-Spawn",
    nextWaypointName = "landing-zone"
})
GROUP_ESCORT = newGroupName
UNIT_ESCORT = newGroupName.."-1"

setFlagOn(FLAG_SKIP_SEARCH_ZONE)

log("Debugging landing zone scenario")

