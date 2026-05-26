return
    timeSinceFlag(FLAG_PLAYER_UNDER_ESCORT, 7) and
    getFlag(FLAG_PLAYER_UNDER_ESCORT) == 1 and
    isUnitInsideMovingZone(UNIT_PLAYER, UNIT_ESCORT, DISTANCE_ESCORT_RANGE)
