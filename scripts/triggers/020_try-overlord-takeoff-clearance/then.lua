setFlagOff("TryOverlordTakeoffClearance")

if isOverlordTuned() then
    setFlagOn("OverlordTakeoffClearanceOK")
else
    textToUnit(UNIT_PLAYER, "(!) Comunicaciones incorrectas", 10)
    setFlagOn("OverlordTakeoffClearance")
end