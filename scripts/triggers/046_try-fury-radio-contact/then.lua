setFlagOff("TryFuryRadioContact")
-- clear previous text
textToUnit(UNIT_PLAYER, "", 1, true)

if isFuryTuned() then
    setFlagOn("FuryRadioContactOK")
else
    textToUnit(UNIT_PLAYER, "(!) Comunicaciones incorrectas", 10)
    setFlagOn(FLAG_FURY_RADIO_CONTACT)
end
