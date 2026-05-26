return
    isUnitInZone(UNIT_PLAYER, ZONE_LANDING_ZONE) and
    getAltitudeAGL(UNIT_PLAYER) < 8 and  -- AGL altitude is in feet
    getGroundSpeed(UNIT_PLAYER) < 1      -- ground speed is in knots
    and chinook.isCargoDoorOpen(UNIT_PLAYER)
