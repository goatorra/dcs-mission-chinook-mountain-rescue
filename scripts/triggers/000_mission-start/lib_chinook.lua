-- draw arguments
local DRAWARG_CARGO_DOOR = 86

-- cockpit arguments
local ARG_PILOT_COMM_PANEL = 591
local ARG_COPILOT_COMM_PANEL = 624

local ARG_ARC186_MODE = 1224
local ARG_ARC186_FREQEMER = 1221
local ARG_ARC186_FREQ10MHZ = 1229
local ARG_ARC186_FREQ1MHZ = 1230
local ARG_ARC186_FREQ0_1MHZ = 1231
local ARG_ARC186_FREQ0_025MHZ = 1232

-- cockpit params
local PARAM_UHF_FREQ = "COMM1_FREQ" -- U2

---@class chinook
chinook = {}

function chinook.isCargoDoorOpen(unitName)
  local unit = findUnit(unitName)
  if not unit then
    return false
  end
  -- Argument 86 corresponds to the cargo door for the Chinook; value > 0.75 means open
  return unit:getDrawArgumentValue(DRAWARG_CARGO_DOOR) > 0.75
end

function chinook.isUHFFrequencyEqualTo(value)
  return isCockpitParamEqualTo(PARAM_UHF_FREQ, value)
end

function chinook.isUHFFrequencyInRange(minimum, maximum)
  return isCockpitParamInRange(PARAM_UHF_FREQ, minimum, maximum)
end

function chinook.commPanel(accessArgument)
  local panel = {}

  local R1_FM1_KNOB = 0
  local R1_FM1_KNOB_PUSHED = 1
  local R2_UHF_KNOB = 2
  local R2_UHF_KNOB_PUSHED = 3
  local R3_VHF_KNOB = 4
  local R3_VHF_KNOB_PUSHED = 5
  local R4_HF_KNOB = 6
  local R4_HF_KNOB_PUSHED = 7
  local R5_FM2_KNOB = 8
  local R5_FM2_KNOB_PUSHED = 9
  local TX_SELECTOR = 22

  function panel.isCommKnobMuted(offset)
    return isCockpitArgumentEqualTo(accessArgument + offset, 0)
  end

  function panel.isR1FM1KnobMuted()
    return panel.commKnobMuted(R1_FM1_KNOB)
  end

  function panel.isR1FM1KnobPulled()
    return panel.commKnobMuted(R1_FM1_KNOB_PUSHED)
  end

  function panel.isR2UHFKnobMuted()
    return panel.commKnobMuted(R2_UHF_KNOB)
  end

  function panel.isR2UHFKnobPulled()
    return panel.commKnobMuted(R2_UHF_KNOB_PUSHED)
  end

  function panel.isR3VHFKnobMuted()
    return panel.commKnobMuted(R3_VHF_KNOB)
  end

  function panel.isR3VHFKnobPulled()
    return panel.commKnobMuted(R3_VHF_KNOB_PUSHED)
  end

  function panel.isR4HFKnobMuted()
    return panel.commKnobMuted(R4_HF_KNOB)
  end

  function panel.isR4HFKnobPulled()
    return panel.commKnobMuted(R4_HF_KNOB_PUSHED)
  end

  function panel.isR5FM2KnobMuted()
    return panel.commKnobMuted(R5_FM2_KNOB)
  end

  function panel.isR5FM2KnobPulled()
    return panel.commKnobMuted(R5_FM2_KNOB_PUSHED)
  end
  
  function panel.getTXSelector()
    local command = string.format([[
        local arg = %d
        local argEquals = function (val)
            return c_argument_in_range(arg, val, val)
        end

        if argEquals(0) then
          return "ICS"
        elseif argEquals(0.05) then
          return "1"
        elseif argEquals(0.1) then
          return "2"
        elseif argEquals(0.15) then
          return "3"
        elseif argEquals(0.2) then
          return "4"
        elseif argEquals(0.25) then
          return "5"
        elseif argEquals(0.3) then
          return "6"
        elseif argEquals(0.35) then
          return "7"
        elseif argEquals(0.4) then
          return "RMT"
        elseif argEquals(0.45) then
          return "BU"
        elseif argEquals(0.5) then
          return "PVT"
        else
          return nil
        end
    ]], accessArgument + TX_SELECTOR)
    return runInMission(command)
  end

  return panel
end

function chinook.getPilotTXSelector()
  return chinook.commPanel(ARG_PILOT_COMM_PANEL).getTXSelector()
end

function chinook.getCoPilotTXSelector()
  return chinook.commPanel(ARG_COPILOT_COMM_PANEL).getTXSelector()
end

function chinook.getARC186Mode()
  local command = string.format([[
      local arg = %d
      local argEquals = function (val)
          return c_argument_in_range(arg, val, val)
      end

      if argEquals(0) then
        return "OFF"
      elseif argEquals(0.1) then
        return "TR"
      elseif argEquals(0.2) then
        return "DF"
      elseif argEquals(1) then
        return "OFF"
      else
        return nil
      end
  ]], ARG_ARC186_MODE)
  return runInMission(command)
end

function chinook.getARC186FrequencyMode()
  local command = string.format([[
      local arg = %d
      local argEquals = function (val)
          return c_argument_in_range(arg, val - 0.0001, val + 0.0001)
      end

      if argEquals(0) then
        return "EMER_FM"
      elseif argEquals(0.1) then
        return "EMER_AM"
      elseif argEquals(0.2) then
        return "MAN"
      elseif argEquals(0.3) then
        return "PRE"
      else
        return nil
      end
  ]], ARG_ARC186_FREQEMER)
  return runInMission(command)
end

function chinook.decomposeARC186Frequency(value)
  -- integer part
  local intPart = math.floor(value)
  -- decimal part as integer
  local decimalPart = math.floor((value - intPart) * 1000 + 0.5)
  -- decompose integer part
  local freq10Mhz = math.floor(intPart / 10)
  local freq1Mhz = intPart % 10
  -- decompose decimal part
  local freq0_1Mhz = math.floor(decimalPart / 100)
  local freq0_025Mhz = decimalPart % 100

  -- convert components to cockpit argument values
  return
      freq10Mhz * 0.05,
      freq1Mhz * 0.1,
      freq0_1Mhz * 0.1,
      freq0_025Mhz * 0.001
end

function chinook.isARC186FrequencyEqualTo(value)
  local val10Mhz,
  val1Mhz,
  val0_1Mhz,
  val0_025Mhz =
      chinook.decomposeARC186Frequency(value)
  
  local command = string.format([[
      local argFreq10Mhz = %d
      local argFreq1Mhz = %d
      local argFreq0_1Mhz = %d
      local argFreq0_025Mhz = %d
      local argEquals = function (arg, val)
        return c_argument_in_range(arg, val - 0.0001, val + 0.0001)
      end

      return tostring(
        argEquals(argFreq10Mhz, %f) and
        argEquals(argFreq1Mhz, %f) and
        argEquals(argFreq0_1Mhz, %f) and
        argEquals(argFreq0_025Mhz, %f)
      )
  ]],
    ARG_ARC186_FREQ10MHZ,
    ARG_ARC186_FREQ1MHZ,
    ARG_ARC186_FREQ0_1MHZ,
    ARG_ARC186_FREQ0_025MHZ,
    val10Mhz,
    val1Mhz,
    val0_1Mhz,
    val0_025Mhz
  )

  return runInMission(command) == "true"
end

function chinook.isARC186FrequencyInRange(minimum, maximum)
  local minFreq10Mhz,
  minFreq1Mhz,
  minFreq0_1Mhz,
  minFreq0_025Mhz =
      chinook.decomposeARC186Frequency(minimum)
  local maxFreq10Mhz,
  maxFreq1Mhz,
  maxFreq0_1Mhz,
  maxFreq0_025Mhz =
      chinook.decomposeARC186Frequency(maximum)

  local command = string.format([[
        local argFreq10Mhz = %d
        local argFreq1Mhz = %d
        local argFreq0_1Mhz = %d
        local argFreq0_025Mhz = %d

        return tostring(
          c_argument_in_range(argFreq10Mhz, %f, %f) &&
          c_argument_in_range(argFreq1Mhz, %f, %f) &&
          c_argument_in_range(argFreq0_1Mhz, %f, %f) &&
          c_argument_in_range(argFreq0_025Mhz, %f, %f)
        )
    ]],
    ARG_ARC186_FREQ10MHZ,
    ARG_ARC186_FREQ1MHZ,
    ARG_ARC186_FREQ0_1MHZ,
    ARG_ARC186_FREQ0_025MHZ,
    minFreq10Mhz, maxFreq10Mhz,
    minFreq1Mhz, maxFreq1Mhz,
    minFreq0_1Mhz, maxFreq0_1Mhz,
    minFreq0_025Mhz, maxFreq0_025Mhz
  )
  return runInMission(command) == "true"
end
