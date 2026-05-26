-- schedule SAM explosions 
scheduleTaskSequence({
    {delay = 5, func = function() 
        explodeUnit(UNIT_SAM_1_LAUNCHER)
    end},
    {delay = 8, func = function()
        explosionAndSmokeInZone(ZONE_SEAD_HIT_1)
    end},
    {delay = 10, func = function()
        explosionAndSmokeInZone(ZONE_SEAD_HIT_2)
    end},
})
