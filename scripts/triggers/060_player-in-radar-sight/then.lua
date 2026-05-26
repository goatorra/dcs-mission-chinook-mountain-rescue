enableGroupsEmission(GRID_SAM)
setFlagOn(FLAG_PLAYER_IN_RADAR_SIGHT)

local dialogs = {
    "Vamos demasiado altos, estos SAM podrían detectarnos.",
    "Tenemos que ir más bajo, somos un blanco fácil aquí arriba.",
    "Desciende, estamos dentro de su cobertura de radar.",
    "A menos que quieras saludar a un SAM en persona, yo iría más bajo.",
    "No digo que vayamos a morir... pero descender mejoraría nuestras probabilidades.",
}
textToUnit(UNIT_PLAYER, "Filo (Copiloto): "..dialogs[math.random(1, #dialogs)])
