return 
    some({
        GROUP_PLAYER,
        GROUP_ESCORT
    }, function(groupName)
        return allOfGroupInZone(groupName, ZONE_HOT_ZONE)
    end) or
    isFlagOn(FLAG_ARRIVED_LANDING_ZONE)
