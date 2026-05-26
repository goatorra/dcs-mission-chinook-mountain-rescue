setFlagOff("TryHammerRadioCheck")

if isHammerTuned() then
    setFlagOn("HammerRadioCheckOK")
else
    textToUnit(UNIT_PLAYER, "(!) Comunicaciones incorrectas", 10)
    setFlagOn("HammerRadioCheck")
end