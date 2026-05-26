-- global variables
EMBARKED_UNITS = {}

-- allies
GROUP_PLAYER = "Player"
UNIT_PLAYER = GROUP_PLAYER .. "-1"
CONST_UNIT_PLAYER = UNIT_PLAYER -- Constant: do not replace 

GROUP_ESCORT = "Escort"
UNIT_ESCORT = GROUP_ESCORT .. "-1"

GROUP_SEAD = "SEAD"

GROUP_RESCUE_INFANTRY = "Rescue-Infantry"
UNIT_RESCUE_INFANTRY_1 = GROUP_RESCUE_INFANTRY .. "-1"
UNIT_RESCUE_INFANTRY_2 = GROUP_RESCUE_INFANTRY .. "-2"
UNIT_RESCUE_INFANTRY_3 = GROUP_RESCUE_INFANTRY .. "-3"
UNIT_RESCUE_INFANTRY_4 = GROUP_RESCUE_INFANTRY .. "-4"
UNIT_RESCUE_INFANTRY_5 = GROUP_RESCUE_INFANTRY .. "-5"

GROUP_RESCUE_VEHICLES = "Rescue-Vehicles"
UNIT_RESCUE_VEHICLE_1 = "Rescue-Vehicle-1"
UNIT_RESCUE_VEHICLE_2 = "Rescue-Vehicle-2"
UNIT_RESCUE_VEHICLE_3 = "Rescue-Vehicle-3"

GROUP_PACKAGE = "Package"
UNIT_PACKAGE_VIP = GROUP_PACKAGE .. "-VIP"
UNIT_PACKAGE_ESCORT_1 = GROUP_PACKAGE .. "-Escort-1"
UNIT_PACKAGE_ESCORT_2 = GROUP_PACKAGE .. "-Escort-2"

CONVOY_ANGEL = {
    UNIT_PACKAGE_VIP,
    UNIT_PACKAGE_ESCORT_1,
    UNIT_PACKAGE_ESCORT_2,
    UNIT_RESCUE_INFANTRY_1,
    UNIT_RESCUE_INFANTRY_2,
    UNIT_RESCUE_INFANTRY_3,
    UNIT_RESCUE_INFANTRY_4,
    UNIT_RESCUE_INFANTRY_5
}

-- enemies
GROUP_SAM_1 = "SAM1"
UNIT_SAM_1_LAUNCHER = GROUP_SAM_1 .. "-Launcher-1"
UNIT_SAM_1_AAA = GROUP_SAM_1 .. "-AAA-1"

GROUP_SAM_2 = "SAM2"
GROUP_SAM_3 = "SAM3"
GROUP_SAM_4 = "SAM4"
GROUP_SAM_5 = "SAM5"
GROUP_SAM_6 = "SAM6"

GRID_SAM = {
    GROUP_SAM_2,
    GROUP_SAM_3,
    GROUP_SAM_4,
    GROUP_SAM_5,
    GROUP_SAM_6,
}

GROUP_LZ_INFANTRY_1 = "LZ-Infantry-1"
GROUP_LZ_INFANTRY_2 = "LZ-Infantry-2"
GROUP_LZ_INFANTRY_3 = "LZ-Infantry-3"
GROUP_LZ_INFANTRY_4 = "LZ-Infantry-4"

-- trigger zones
ZONE_TAKEOFF = "Takeoff"
ZONE_CONTACT_FURY = "ContactFury"
ZONE_SEAD_STRIKE = "SEADStrike"
ZONE_SEAD_HIT_1 = "Sead-Hit-1"
ZONE_SEAD_HIT_2 = "Sead-Hit-2"
ZONE_RADAR_RANGE = "RadarRange"
ZONE_SEARCH_AREA = "SearchArea"
ZONE_HOT_ZONE = "HotZone"
ZONE_LANDING_ZONE = "LandingZone"


-- distances (in meters)
DISTANCE_ESCORT_RANGE = 3000
DISTANCE_EMBARK_RANGE = 30

-- altitudes (MSL in feet)
ALTITUDE_RADAR_SIGHT = 6500

-- unit frequencies
FREQUENCY_HAMMER = 124.5
FREQUENCY_OVERLORD = 251
FREQUENCY_FURY = 254.5
FREQUENCY_ANGEL = 30

-- flags
FLAG_PLAYER_DEPARTURE_CHECK = "PlayerDepartureCheck"
FLAG_PLAYER_UNDER_ESCORT = "PlayerUnderEscort"
FLAG_FURY_RADIO_CONTACT = "FuryRadioContact"
FLAG_SEAD_INTERVENTION = "SEADIntervention"
FLAG_PLAYER_IN_RADAR_SIGHT = "PlayerInRadarSight"
FLAG_SKIP_SEARCH_ZONE = "SkipSearchZone"
FLAG_ANGEL_RADIO_CONTACT = "AngelRadioContact"
FLAG_ANGEL_SMOKE_SPOTTED = "AngelSmokeSpotted"
FLAG_ARRIVED_LANDING_ZONE = "ArrivedLandingZone"
FLAG_PLAYER_ENTERED_LZ = "PlayerEnteredLZ"
FLAG_PLAYER_LANDED_IN_LZ = "PlayerLandedInLZ"
FLAG_ANGEL_EMBARKING = "AngelEmbarking"
FLAG_PACKAGE_EMBARKED = "PackageEmbarked"
FLAG_NO_ONE_BEHIND = "NoOneBehind"
FLAG_PLAYER_LEFT_LZ = "PlayerLeftLZ"

-- flags initial state (non-zero values)
--setFlag(FLAG_ESCORT_AWAITING_PLAYER, 1)

-- initial state of groups
disableGroupsEmission(GRID_SAM)


-- mission-specific functions

function isOverlordTuned()
    return chinook.isUHFFrequencyEqualTo(FREQUENCY_OVERLORD) and chinook.getTXSelector() == "2"
end

function isFuryTuned()
    return chinook.isUHFFrequencyEqualTo(FREQUENCY_FURY) and chinook.getTXSelector() == "2"
end

function isHammerTuned()
    --[[
        VHF radio (ARC186)
        The Chinook module is not exposing the VHF radio frequency.
        In PRESET mode, the frequency tuned in the CDU cannot be verified, so we'll consider 
        any tuned frequency as valid
    ]]
    local txSelector = chinook.getPilotTXSelector()
    local mode = chinook.getARC186Mode()
    local frequencyMode = chinook.getARC186FrequencyMode()

    local isTxCorrect = (txSelector == "3")
    local isRadioInTR = (mode == "TR")

    local isManualMatch = chinook.isARC186FrequencyEqualTo(FREQUENCY_HAMMER)
    local isPresetMode = (frequencyMode == "PRE")
    local isManualModeValid = (frequencyMode == "MAN" and isManualMatch)

    -- in PRESET mode cannott check the frequency tuned in the CDU, so we
    return isTxCorrect
        and isRadioInTR
        and (isPresetMode or isManualModeValid)
end

function isAngelTuned()
    --[[
        FM 30.000
        chinook.isFM1FrequencyEqualTo(30.000)
        chinook.isFM5FrequencyEqualTo(30.000)
        The Chinook module is not exposing the FM radio frequency, so we'll consider 
        any tuned frequency as valid
    ]]
    local tx = chinook.getPilotTXSelector()
    return tx == "1" or tx == "5"
end

function embark(unitName)
    log("embarked", unitName)
    destroyUnit(unitName)
    table.insert(EMBARKED_UNITS, unitName)
end

function isEmbarked(unitName)
    return contains(EMBARKED_UNITS, unitName)
end

function killIfNotEmbarked(unitName)
    if not isEmbarked(unitName) then
        killUnit(unitName)
        log(unitName, "killed")
    end
end

function isUnitDeadOrEmbarked(unitName)
    return isUnitDead(unitName) or isEmbarked(unitName)
end
