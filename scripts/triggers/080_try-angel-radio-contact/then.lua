setFlagOff("TryAngelRadioContact")
-- clear previous text
textToUnit(UNIT_PLAYER, "", 1, true)

if isAngelTuned() then
    setFlagOn("AngelRadioContactOK")
else
    textToUnit(UNIT_PLAYER, "(!) Comunicaciones incorrectas", 10)
    setFlagOn("AngelRadioContact")
end
