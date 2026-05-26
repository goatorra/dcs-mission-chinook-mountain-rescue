return
    some({
        GROUP_PLAYER,
        GROUP_ESCORT
    }, function(groupName)
        return isPartOfGroupInZone(groupName, ZONE_SEAD_STRIKE)
    end) or
    isFlagOn(FLAG_SEAD_INTERVENTION)
