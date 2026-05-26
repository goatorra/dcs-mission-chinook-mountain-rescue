for _, unitName in ipairs(CONVOY_ANGEL) do
    if isUnitAlive(unitName) and isUnitInsideMovingZone(unitName, UNIT_PLAYER, DISTANCE_EMBARK_RANGE) then
        embark(unitName)
    end
end

-- this condition must be satisfied only once
if isEmbarked(UNIT_PACKAGE_VIP) and not VipEmbarked then
    setFlagOn(FLAG_PACKAGE_EMBARKED)
    -- make the rest of the troops go to extraction point
    setROE(GROUP_RESCUE_INFANTRY, ROE.WEAPON_HOLD)
    setAlarmState(GROUP_RESCUE_INFANTRY, ALARM_STATE.GREEN)
    setInvisibleToAI(GROUP_RESCUE_INFANTRY)
    setAITask(GROUP_RESCUE_INFANTRY, "embark")
    -- notify the player that VIP is onboard
    textToUnit(UNIT_PLAYER, "Filo (Copiloto): ¡Paquete recuperado! Tenemos a Nomad. Podemos salir de aquí o extraer al resto de nuestros muchachos. ¡Tú decides!")
    VipEmbarked = true
end

if every(CONVOY_ANGEL, isUnitDeadOrEmbarked) then
    setFlagOn(FLAG_NO_ONE_BEHIND)
    textToUnit(UNIT_PLAYER, "Filo (Copiloto): ¡Todas las tropas a bordo! ¡Despega y salgamos de aquí echando leches!")
    setFlagOff(FLAG_ANGEL_EMBARKING)
end
