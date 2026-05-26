-- make our escort patrolling the LZ
setFlagOff(FLAG_PLAYER_UNDER_ESCORT)
-- Ensure our escort resumes their route
resumeRoute(GROUP_ESCORT)

-- mark the LZ with green smoke
throwSmoke(ZONE_LANDING_ZONE, SMOKE_COLOR.GREEN)

-- wait until player sees the green smoke
textToUnit(UNIT_PLAYER, "Pulse BARRA ESPACIADORA cuando vea el humo verde")
startWaitUserResponse(FLAG_ANGEL_SMOKE_SPOTTED)
