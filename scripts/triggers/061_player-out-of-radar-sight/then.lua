disableGroupsEmission(GRID_SAM)
setFlagOff(FLAG_PLAYER_IN_RADAR_SIGHT)

local dialogs = {
    "Así está mejor, estamos por debajo de su radar.",
    "Mucho mejor, así nos mantenemos fuera de sus pantallas.",
    "Bien, volvemos al terreno, más difícil de rastrear.",
    "Sí, esta altitud me gusta mucho más.",
    "Esa es la idea, mucho mejor para nuestra esperanza de vida.",
}
textToUnit(UNIT_PLAYER, "Filo (Copiloto): "..dialogs[math.random(1, #dialogs)])
