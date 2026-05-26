textToUnit(UNIT_PLAYER, "Filo (Copiloto): Estamos en la zona de búsqueda. Espero que nuestros chicos estén bien.", 5)

scheduleTask(function()
    textToUnit(UNIT_PLAYER, "Sintonice ÁNGEL y pulse BARRA ESPACIADORA para establecer contacto", 1000)
    setFlagOn(FLAG_ANGEL_RADIO_CONTACT)
end, 7)
