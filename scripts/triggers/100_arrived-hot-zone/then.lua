-- make our escort patrolling the LZ
setFlagOff(FLAG_PLAYER_UNDER_ESCORT)
-- Ensure our escort resumes their route
resumeRoute(GROUP_ESCORT)

-- activate enemies
activateGroups({
    GROUP_LZ_INFANTRY_1,
    GROUP_LZ_INFANTRY_2,
    GROUP_LZ_INFANTRY_3,
    GROUP_LZ_INFANTRY_4
})

-- schedule the allies' death 
scheduleTaskSequence({
    {delay = 180, func = function() killIfNotEmbarked(UNIT_RESCUE_INFANTRY_1) end},
    {delay = 240, func = function() killIfNotEmbarked(UNIT_RESCUE_INFANTRY_4) end},
    {delay = 270, func = function() killIfNotEmbarked(UNIT_RESCUE_INFANTRY_3) end},
    {delay = 300, func = function() killIfNotEmbarked(UNIT_RESCUE_INFANTRY_2) end},
    {delay = 320, func = function() killIfNotEmbarked(UNIT_RESCUE_INFANTRY_5) end},
    {delay = 340, func = function() killIfNotEmbarked(UNIT_PACKAGE_ESCORT_1) end},
    {delay = 400, func = function() killIfNotEmbarked(UNIT_PACKAGE_ESCORT_2) end},
    {delay = 420, func = function() killIfNotEmbarked(UNIT_PACKAGE_VIP) end},
})

