-- global variables
LAST_GROUP_ID = 70000
LAST_UNIT_ID = 70000

GROUPS = {}
UNITS = {}

local function indexGroup(group)
  GROUPS[group.name] = {
    name = group.name,
    units = {},
    lostUnits = {},
    isAlive = function(self)
      if self.respawnedGroup then
        return GROUPS[self.respawnedGroup]:isAlive()
      end
      return #self.lostUnits < #group.units
    end
  }
  for _, unit in pairs(group.units) do
    UNITS[unit.name] = {
      name = unit.name,
      alive = true,
      group = GROUPS[group.name],
      isAlive = function(self)
        return self.alive
      end
    }
    table.insert(GROUPS[group.name].units, UNITS[unit.name])
  end
end

-- Index mission units and groups
for _, coalition in pairs(env.mission.coalition) do
  if type(coalition) == 'table' then
    if coalition.country then
      for _, country in pairs(coalition.country) do
        for categoryName, category in pairs(country) do
          if categoryName == "helicopter" or categoryName == "ship" or categoryName == "plane" or categoryName == "vehicle" then     -- only these types have points
            if ((type(category) == 'table') and category.group and (type(category.group) == 'table') and (#category.group > 0)) then --there's a group!
              for _, group in pairs(category.group) do
                indexGroup(group)
              end
            end
          end
        end
      end
    end
  end
end


-- Register dead units/groups
world.addEventHandler({
  onEvent = function(self, event)
    if event.id == world.event.S_EVENT_UNIT_LOST then
      local unit = event.initiator
      if unit.getGroup then
        local unitName = unit:getName()
        local unitData = getUnit(unitName)
        local group = unitData.group
        -- set unit as not alive
        UNITS[unitName].alive = false
        -- add a dead unit to group
        table.insert(group.lostUnits, unitName)
      end
    end
  end
})

function log(...)
  local args = { ... }

  for i, v in ipairs(args) do
    args[i] = tostring(v)
  end

  textToAll(table.concat(args, " "))
end

function textToAll(text, displayTime, clearView)
  displayTime = displayTime or 10
  clearView = clearView or false
  trigger.action.outText(text, displayTime, clearView)
end

function textToUnit(unitName, text, displayTime, clearView)
  displayTime = displayTime or 10
  clearView = clearView or false
  local unit = getUnitRef(unitName)
  if unit then
    trigger.action.outTextForUnit(unit:getID(), text, displayTime, clearView)
  end
end

function getGroup(groupName)
  local group = GROUPS[groupName]
  if not group then
    log("Error: Group " .. groupName .. " not found")
  end
  return group
end

function findGroup(groupName)
  local group = getGroup(groupName)
  if group then
    return Group.getByName(group.respawnedGroup or group.name)
  end
end

function getUnit(unitName)
  local unit = UNITS[unitName]
  if not unit then
    log("Error: Unit " .. unitName .. " not found")
  end
  return unit
end

function getUnitRef(unitName)
  local unit = getUnit(unitName)
  if unit then
    return Unit.getByName(unit.name)
  end
end

function findUnit(unitName)
  local unit = getUnit(unitName)
  if unit then
    return Unit.getByName(unit.name)
  end
end

function findZone(zoneName)
  local zone = trigger.misc.getZone(zoneName)
  if not zone then
    log("Error: Zone " .. zoneName .. " not found")
    return
  end
  return zone
end

function findWaypoint(groupName, waypointName)
  local groupData = getGroupData(groupName)
  if groupData then
    local waypoint = findValue(groupData.route.points, function(point)
      return point.name == waypointName
    end)
    if not waypoint then
      log("Error: Waypoint " .. waypointName .. " not found in group " .. groupName .. "!")
      return
    end
    return waypoint
  end
end

function findWaypointIndex(groupName, waypointName)
  local groupData = getGroupData(groupName)
  if groupData then
    local index = findIndex(groupData.route.points, function(point)
      return point.name == waypointName
    end)
    if not index then
      log("Error: Waypoint " .. waypointName .. " not found in group " .. groupName .. "!")
      return
    end
    return index
  end
end

function getGroupData(groupName)
  for _, coalition in pairs(env.mission.coalition) do
    if type(coalition) == 'table' then
      if coalition.country then
        for _, country in pairs(coalition.country) do
          for categoryName, category in pairs(country) do
            if categoryName == "helicopter" or categoryName == "ship" or categoryName == "plane" or categoryName == "vehicle" then     -- only these types have points
              if ((type(category) == 'table') and category.group and (type(category.group) == 'table') and (#category.group > 0)) then --there's a group!
                for _, group in pairs(category.group) do
                  if group and group.name == groupName then                                                                            -- this is the group we are looking for
                    local groupData = deepCopy(group)
                    groupData.country = { id = country.id, name = country.name }
                    groupData.category = resolveCategory(categoryName)
                    return groupData
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  log("Data from group " .. groupName .. " not found")
end

function getTriggeredAction(groupName, triggeredActionName)
  local groupData = getGroupData(groupName)
  if groupData then
    for _, task in pairs(groupData.tasks) do
      if task.name == triggeredActionName then
        return task
      end
    end
  end
  log("Triggered action '" .. triggeredActionName .. "' not found in group " .. groupName)
end

--- Creates a deep copy of a object.
-- Usually this object is a table.
-- See also: from http://lua-users.org/wiki/CopyTable
-- @param object object to copy
-- @return copy of object
function deepCopy(object)
  local lookup_table = {}
  local function _copy(object)
    if type(object) ~= "table" then
      return object
    elseif lookup_table[object] then
      return lookup_table[object]
    end
    local new_table = {}
    lookup_table[object] = new_table
    for index, value in pairs(object) do
      new_table[_copy(index)] = _copy(value)
    end
    return setmetatable(new_table, getmetatable(object))
  end
  return _copy(object)
end

function getCountryName(countryId)
  for id, name in pairs(country.name) do
    if id == countryId then
      return name
    end
  end
  log("Country " .. countryId .. " not found")
end

function resolveCategory(categoryName)
  for name, id in pairs(Unit.Category) do
    if tostring(name) == string.upper(categoryName) then
      return { id = id, name = name }
    end
  end
  if string.upper(categoryName) == 'VEHICLE' or string.upper(categoryName) == 'GROUND' then
    return { id = 2, name = 'GROUND_UNIT' }
  elseif string.upper(categoryName) == 'PLANE' then
    return { id = 0, name = 'AIRPLANE' }
  end
  return {}
end

function getNextGroupId()
  LAST_GROUP_ID = LAST_GROUP_ID + 1
  return LAST_GROUP_ID
end

function getNextUnitId()
  LAST_UNIT_ID = LAST_UNIT_ID + 1
  return LAST_UNIT_ID
end

function getOriginalGroupName(groupName)
  local hashIndex = string.find(groupName, "#")
  if hashIndex then
    return string.sub(groupName, 1, hashIndex - 1)
  else
    return groupName
  end
end

function getRespawnedGroupName(groupName, newGroupId)
  local originalGroupName = getOriginalGroupName(groupName)
  return originalGroupName .. "#" .. newGroupId
end

function reindexWaypointTasks(tasks, offset)
  local innerOffset = offset - 1 -- waypoints indexes are 1-based
  if not tasks then
    return
  end

  for _, task in ipairs(tasks) do
    local wrappedAction = task.params and task.params.task or {}
    local action = wrappedAction.params and wrappedAction.params.action or {}
    local actionParams = action.params or {}
    local fromWaypointIndex = actionParams.fromWaypointIndex
    if fromWaypointIndex and fromWaypointIndex > innerOffset then
      actionParams.fromWaypointIndex = fromWaypointIndex - innerOffset
    end
    local goToWaypointIndex = actionParams.goToWaypointIndex
    if goToWaypointIndex and goToWaypointIndex > innerOffset then
      actionParams.goToWaypointIndex = goToWaypointIndex - innerOffset
    end
  end
end

function trimWaypointsFrom(points, waypointName)
  local startIndex = findIndex(points, function(point)
    return point.name == waypointName
  end)
  if not startIndex then
    log("Waypoint '" .. waypointName .. "' not found")
    return points
  end

  local newPoints = trim(points, startIndex)

  for _, point in ipairs(newPoints) do
    local comboTask = point.task or {}
    local tasks = comboTask.params and comboTask.params.tasks or {}
    reindexWaypointTasks(tasks, startIndex)
  end

  return newPoints
end

function cloneWaypoints(sourceGroupName, destinationGroupName, firstWaypointName)
  local sourceGroupData = getGroupData(sourceGroupName)
  if not sourceGroupData then
    return
  end

  local destinationGroupData = getGroupData(destinationGroupName)
  if not destinationGroupData then
    return
  end

  destinationGroupData.route.points = trimWaypointsFrom(sourceGroupData.route.points, firstWaypointName)
end

-- Calculates heading (radians) from point1 to point2 (waypoint coordinates)
function getHeadingFromPoints(p1, p2)
  local dx = p2.x - p1.x
  local dy = p2.y - p1.y

  return math.atan2(dy, dx)
end

function getInitialHeadingFromRoute(route)
  if (route.points and #route.points > 0) then
    return getHeadingFromPoints(route.points[1], route.points[2])
  end
  return 0
end

--[[
  props is a table with the following properties:
  {
    newGroupName = new group name,
    spawnZoneName = the group will be spawned in the position of this trigger zone,
    nextWaypointName = the group will head to this waypoint, and it will be spawned at the altitude and speed of that waypoint,
  }
]]
function cloneGroup(groupName, props)
  props = props or {}

  local groupData = getGroupData(groupName)
  if not groupData then
    return
  end

  local newGroup = deepCopy(groupData)
  newGroup.groupId = getNextGroupId()
  newGroup.name = props.newGroupName or getRespawnedGroupName(groupData.name, newGroup.groupId)

  local groupOriginalPosition = { x = newGroup.x, y = newGroup.y }
  local newHeading = nil
  if props.spawnZoneName then
    local zone = findZone(props.spawnZoneName)
    if zone then
      local newPoint = { x = zone.point.x, y = zone.point.z } -- trigger zones have different coordinates than group's waypoints
      newGroup.x = newPoint.x
      newGroup.y = newPoint.y
      newGroup.route.points = trimWaypointsFrom(newGroup.route.points, props.nextWaypointName) -- TODO: Validate that a next waypoint has been specified or take the first waypoint
      newHeading = getHeadingFromPoints(newPoint, newGroup.route.points[1])
    end
  elseif props.nextWaypointName then
    local waypoint = findValue(newGroup.route.points, function(point)
      return point.name == props.nextWaypointName
    end)
    if waypoint then
      newGroup.x = waypoint.x
      newGroup.y = waypoint.y
      newGroup.route.points = trimWaypointsFrom(newGroup.route.points, props.nextWaypointName)
      newHeading = getInitialHeadingFromRoute(newGroup.route)
    end
  end

  local positionChanged =
      (newGroup.x ~= groupOriginalPosition.x) or
      (newGroup.y ~= groupOriginalPosition.y)

  for unitIndex, unit in pairs(newGroup.units) do
    unit.unitId = getNextUnitId()
    unit.name = newGroup.name .. '-' .. unitIndex

    if positionChanged then
      local unitOffsetX = unit.x - groupOriginalPosition.x
      local unitOffsetY = unit.y - groupOriginalPosition.y
      unit.x = newGroup.x + unitOffsetX
      unit.y = newGroup.y + unitOffsetY
    end
    if newHeading then
      unit.heading = newHeading
      unit.psi = -newHeading
    end
  end

  --update and verify any self tasks
  if newGroup.route and newGroup.route.points then
    for _, pData in pairs(newGroup.route.points) do
      if pData.task and pData.task.params and pData.task.params.tasks and #pData.task.params.tasks > 0 then
        for _, tData in pairs(pData.task.params.tasks) do
          if tData.params and tData.params.action then
            if tData.params.action.id == "EPLRS" then
              tData.params.action.params.groupId = newGroup.groupId
            elseif tData.params.action.id == "ActivateBeacon" or tData.params.action.id == "ActivateICLS" then
              tData.params.action.params.unitId = newGroup.units[1].unitId
            end
          end
        end
      end
    end
  end

  coalition.addGroup(newGroup.country.id, newGroup.category.id, newGroup)

  indexGroup(newGroup)

  return newGroup
end

function respawnGroup(groupName)
  local clonedGroup = cloneGroup(groupName)
  if not clonedGroup then
    return
  end

  GROUPS[groupName].respawnedGroup = clonedGroup.name

  if clonedGroup.lateActivation then
    activateGroup(groupName)
  end
end

function getFlag(flagName)
  return trigger.misc.getUserFlag(flagName)
end

function isFlagOn(flagName)
  return getFlag(flagName) == 1
end

function isFlagOff(flagName)
  return getFlag(flagName) == 0
end

function setFlag(flagName, value)
  trigger.action.setUserFlag(flagName, value)
end

function setFlagOn(flagName)
  setFlag(flagName, 1)
end

function setFlagOff(flagName)
  setFlag(flagName, 0)
end

function timeSinceFlag(flagName, seconds)
  local command = string.format([[
    return tostring(
      c_time_since_flag("%s", %d)
    )
  ]], flagName, seconds)
  local output = runInMission(command)
  return output == "true"
end

-- Smoke color values
SMOKE_COLOR = {
  RED = trigger.smokeColor.Red,
  GREEN = trigger.smokeColor.Green,
  BLUE = trigger.smokeColor.Blue,
  WHITE = trigger.smokeColor.White,
  ORANGE = trigger.smokeColor.Orange
}

function throwSmoke(zoneName, smokeColorEnum)
  local zone = findZone(zoneName)
  if not zone then
    return
  end

  if isValidEnumValue(SMOKE_COLOR, smokeColorEnum) then
    local point = {
      x = zone.point.x,
      y = land.getHeight({ x = zone.point.x, y = zone.point.z }) + 2,
      z = zone.point.z,
    }
    trigger.action.smoke(point, smokeColorEnum)
  else
    log("Invalid Smoke Color value:", smokeColorEnum)
  end
end

function activateGroup(groupName)
  local group = findGroup(groupName)
  if group then
    Group.activate(group)
  end
end

function activateGroups(groupList)
  for _, groupName in ipairs(groupList) do
    activateGroup(groupName)
  end
end

function deactivateGroup(groupName)
  local group = findGroup(groupName)
  if group then
    trigger.action.deactivateGroup(group)
  end
end

function deactivateGroups(groupList)
  for _, groupName in ipairs(groupList) do
    deactivateGroup(groupName)
  end
end

function destroyUnit(unitName)
  local unit = getUnitRef(unitName)
  --local unit = findUnit(unitName)
  if unit then
    unit:destroy()
  end
end

function setLife(unitName, value)
  local unit = findUnit(unitName)
  if unit then
    local percentage = value * 100
    local command = string.format("a_unit_set_life_percentage(%d, %d)", unit:getID(), percentage)
    net.dostring_in("mission", command)
  end
end

function killUnit(unitName)
  setLife(unitName, 0)
end

function killGroup(groupName)
  local group = findGroup(groupName)
  if group then
    local units = group:getUnits()
    for _, unit in ipairs(units) do
      killUnit(unit:getName())
    end
  end
end

function isValidEnumValue(enumTable, value)
  for _, v in pairs(enumTable) do
    if v == value then
      return true
    end
  end
  return false
end

function getController(groupName)
  local group = findGroup(groupName)
  if group then
    return group:getController()
  end
end

-- ROE values
ROE = {
  OPEN_FIRE = AI.Option.Ground.val.ROE.OPEN_FIRE,
  RETURN_FIRE = AI.Option.Ground.val.ROE.RETURN_FIRE,
  WEAPON_HOLD = AI.Option.Ground.val.ROE.WEAPON_HOLD,
}

--- Sets the Rules of Engagement (ROE) for a group using an enum value.
-- @param groupName The name of the group.
-- @param roeEnum The ROE enum value, e.g. ROE.WEAPON_HOLD.
function setROE(groupName, roeEnum)
  local controller = getController(groupName)
  if controller then
    if isValidEnumValue(ROE, roeEnum) then
      controller:setOption(AI.Option.Ground.id.ROE, roeEnum)
    else
      log("Invalid ROE value:", roeEnum)
    end
  end
end

-- Alarm State values
ALARM_STATE = {
  AUTO = AI.Option.Ground.val.ALARM_STATE.AUTO,
  GREEN = AI.Option.Ground.val.ALARM_STATE.GREEN,
  RED = AI.Option.Ground.val.ALARM_STATE.RED
}

--- Sets the Alarm State for a group using a simple string.
-- @param groupName The name of the group.
-- @param alarmStateType A string, e.g. "AUTO", "GREEN", "RED".
function setAlarmState(groupName, alarmStateEnum)
  local controller = getController(groupName)
  if controller then
    if isValidEnumValue(ALARM_STATE, alarmStateEnum) then
      controller:setOption(AI.Option.Ground.id.ALARM_STATE, alarmStateEnum)
    else
      log("Invalid Alarm State value:", alarmStateEnum)
    end
  end
end

-- Reaction to threat values
REACTION_TO_THREAT = {
  NO_REACTION          = AI.Option.Air.val.REACTION_ON_THREAT.NO_REACTION,
  PASSIVE_DEFENCE      = AI.Option.Air.val.REACTION_ON_THREAT.PASSIVE_DEFENCE,
  EVADE_FIRE           = AI.Option.Air.val.REACTION_ON_THREAT.EVADE_FIRE,
  BYPASS_AND_ESCAPE    = AI.Option.Air.val.REACTION_ON_THREAT.BYPASS_AND_ESCAPE,
  ALLOW_ABORT_MISSION  = AI.Option.Air.val.REACTION_ON_THREAT.ALLOW_ABORT_MISSION,
  AAA_EVADE_FIRE       = 5 -- Note: Does not actually exist in the enum table
}

-- It only works for air units
function setReactionToThreat(groupName, reactionToThreatEnum)
  local controller = getController(groupName)
  if controller then
    if isValidEnumValue(REACTION_TO_THREAT, reactionToThreatEnum) then
      controller:setOption(AI.Option.Air.id.REACTION_ON_THREAT, reactionToThreatEnum)
    else
      log("Invalid Reaction to Threat value:", reactionToThreatEnum)
    end
  end
end

function setInvisibleToAI(groupName, value)
  local value = value ~= false
  local controller = getController(groupName)
  if controller then
    controller:setCommand({ id = 'SetInvisible', params = { value = value } })
  end
end

function setVisibleToAI(groupName)
  setInvisibleToAI(groupName, false)
end

function pushAITask(groupName, triggeredActionName)
  local controller = getController(groupName)
  if controller then
    local task = getTriggeredAction(groupName, triggeredActionName)
    if task then
      controller:pushTask(task)
    end
  end
end

function setAITask(groupName, triggeredActionName)
  local controller = getController(groupName)
  if controller then
    local task = getTriggeredAction(groupName, triggeredActionName)
    if task then
      controller:setTask(task)
    end
  end
end

function goToWaypoint(groupName, fromWaypointNumber, toWaypointNumber)
  local controller = getController(groupName)
  if controller then
    controller:setCommand({
      id = 'SwitchWaypoint',
      params = {
        fromWaypointIndex = fromWaypointNumber,
        goToWaypointIndex = toWaypointNumber,
      }
    })
  end
end

function goToWaypointName(groupName, fromWaypointName, toWaypointName)
  local fromIndex = findWaypointIndex(groupName, fromWaypointName)
  local toIndex = findWaypointIndex(groupName, toWaypointName)

  if fromIndex and toIndex then
    goToWaypoint(groupName, fromIndex, toIndex)
  end
end

function goToNextWaypoint(groupName, fromWaypointName)
  local fromIndex = findWaypointIndex(groupName, fromWaypointName)
  if fromIndex then
    goToWaypoint(groupName, fromIndex, fromIndex + 1)
  end
end

-- Alarm State values
ORBIT_PATTERN = {
  CIRCLE = 'Circle',
  RACE_TRACK = 'Race-Track'
}

--- Makes the group orbit around a point
-- @param groupName The name of the group.
-- @param opts Table of orbit options:
--        pattern: Orbit pattern, e.g. "CIRCLE", "RACE_TRACK" (default: ORBIT_PATTERN.CIRCLE)
--        point: center of the orbit {x, y, z} (default: current position)
--        altitude: orbit altitude (default: current altitude)
--        speed: orbit speed (default: 5)
function orbit(groupName, opts)
  opts = opts or {}
  local group = findGroup(groupName)
  if group then
    local leader = group:getUnit(1)
    local position = leader:getPoint()
    local defaultPoint = { x = position.x, y = position.z, z = position.y }
    local point = opts.point or defaultPoint
    local altitude = opts.altitude or position.y
    local pattern = opts.pattern or ORBIT_PATTERN.CIRCLE
    local speed = opts.speed or getGroundSpeed(leader:getName())

    local controller = group:getController()
    controller:pushTask({
      id = 'Orbit',
      params = {
        pattern = pattern,
        point = point,
        speed = speed,
        altitude = altitude,
      }
    })
  end
end

function resumeRoute(groupName)
  local controller = getController(groupName)
  if controller then
    controller:setTask({
      id = 'Mission'
    })
  end
end

function setRoute(groupName, route)
  local controller = getController(groupName)
  if controller then
    controller:setTask({
      id = 'Mission',
      params = {
        airborne = true,
        route = route
      }
    })
  end
end

function isUnitAlive(unitName)
  local unit = getUnit(unitName)
  return unit:isAlive()
  -- return suppressErrors(function()
  --   local unit = findUnit(unitName)
  --   if not unit then
  --     return false
  --   end

  --   return unit:isExist() and unit:getLife() > 0
  -- end)
end

function isUnitDead(unitName)
  return not isUnitAlive(unitName)
end

function isGroupAlive(groupName)
  local group = getGroup(groupName)
  return group:isAlive()
end

function isGroupDead(groupName)
  return not isGroupAlive(groupName)
end

function setGroupEmission(groupName, value)
  local group = findGroup(groupName)
  if group then
    group:enableEmission(value)
  end
end

function enableGroupEmission(groupName)
  setGroupEmission(groupName, true)
end

function enableGroupsEmission(groupList)
  for _, groupName in ipairs(groupList) do
    enableGroupEmission(groupName)
  end
end

function disableGroupEmission(groupName)
  setGroupEmission(groupName, false)
end

function disableGroupsEmission(groupList)
  for _, groupName in ipairs(groupList) do
    disableGroupEmission(groupName)
  end
end

function explosionAtPoint(point, power)
  local power = power or 1000
  if point then
    trigger.action.explosion(point, power)
  end
end

function explosionInZone(zoneName, power)
  local zone = findZone(zoneName)
  if zone then
    local point = {
      x = zone.point.x,
      y = land.getHeight({ x = zone.point.x, y = zone.point.z }),
      z = zone.point.z,
    }
    explosionAtPoint(point, power)
  end
end

function explodeUnit(unitName, power)
  local unit = findUnit(unitName)
  if unit then
    explosionAtPoint(unit:getPoint(), power)
  end
end

-- presets
-- 1 = small smoke and fire
-- 2 = medium smoke and fire
-- 3 = large smoke and fire
-- 4 = huge smoke and fire
-- 5 = small smoke
-- 6 = medium smoke
-- 7 = large smoke
-- 8 = huge smoke

-- Smoke presets
SMOKE_PRESET = {
  SMALL_SMOKE_AND_FIRE = 1,
  MEDIUM_SMOKE_AND_FIRE = 2,
  LARGE_SMOKE_AND_FIRE = 3,
  HUGE_SMOKE_AND_FIRE = 4,
  SMALL_SMOKE = 5,
  MEDIUM_SMOKE = 6,
  LARGE_SMOKE = 7,
  HUGE_SMOKE = 8
}
function smokeAtPoint(point, preset, density, name)
  local preset = preset or SMOKE_PRESET.SMALL_SMOKE_AND_FIRE
  local density = density or 1
  trigger.action.effectSmokeBig(point, preset, density, name)
end

function smokeInZone(zoneName, preset, density, name)
  local zone = findZone(zoneName)
  if zone then
    local point = {
      x = zone.point.x,
      y = land.getHeight({ x = zone.point.x, y = zone.point.z }),
      z = zone.point.z,
    }
    smokeAtPoint(point, preset, density, name)
  end
end

function explosionAndSmokeInZone(zoneName, explosionPower, smokePreset, smokeDensity, smokeName)
  explosionInZone(zoneName, explosionPower)
  smokeInZone(zoneName, smokePreset, smokeDensity, smokeName)
end

function smokeOnUnit(unitName, preset, density, name)
  local unit = findUnit(unitName)
  if unit then
    smokeAtPoint(unit:getPoint(), preset, density, name)
  end
end

-- Flare signal colors
FLARE_COLOR = {
  GREEN = trigger.flareColor.Green,
  RED = trigger.flareColor.Red,
  WHITE = trigger.flareColor.White,
  YELLOW = trigger.flareColor.Yellow
}
function signalFlareAtPoint(point, color, azimuth)
  local color = color or FLARE_COLOR.GREEN
  local azimuth = azimuth or 0
  trigger.action.signalFlare(point, color, azimuth)
end

function signalFlareOnUnit(unitName, color, azimuth)
  local unit = findUnit(unitName)
  if unit then
    signalFlareAtPoint(unit:getPoint(), color, azimuth)
  end
end

function some(items, predicate)
  for _, value in ipairs(items) do
    if predicate(value) then
      return true
    end
  end
  return false
end

function every(items, predicate)
  for _, value in ipairs(items) do
    if not predicate(value) then
      return false
    end
  end
  return true
end

function none(items, predicate)
  for _, value in ipairs(items) do
    if predicate(value) then
      return false
    end
  end
  return true
end

function findIndex(items, predicate)
  for index, value in ipairs(items) do
    if predicate(value) then
      return index
    end
  end
end

function findValue(items, predicate)
  for _, value in ipairs(items) do
    if predicate(value) then
      return value
    end
  end
end

function trim(items, startKey, endKey)
  local result = {}
  local isInRange = false
  for key, value in ipairs(items) do
    if key == startKey then
      isInRange = true
    end
    if isInRange then
      table.insert(result, value)
    end
    if endKey and key == endKey then
      break
    end
  end
  return result
end

function contains(tbl, value)
  for _, v in ipairs(tbl) do
    if v == value then
      return true
    end
  end
  return false
end

function getAltitudeMSL(unitName)
  local unit = findUnit(unitName)
  if not unit then
    return 0
  end

  local pos = unit:getPoint()
  return pos.y * 3.28084 -- return altitude in feet
end

function getAltitudeAGL(unitName)
  local unit = findUnit(unitName)
  if not unit then
    return 0
  end

  local pos = unit:getPoint()
  local terrainAltitude = land.getHeight({ x = pos.x, y = pos.z }) -- z is north, x is east
  local agl = pos.y - terrainAltitude
  return agl * 3.28084                                             -- return altitude in feet
end

function getGroundSpeed(unitName)
  local unit = findUnit(unitName)
  if not unit then
    return 0
  end

  local velocity = unit:getVelocity() -- table {x, y, z} in m/s
  -- ground speed is horizontal (ignore y component)
  local groundspeed = math.sqrt(velocity.x ^ 2 + velocity.z ^ 2)
  local groundspeed_knots = groundspeed * 1.94384
  return groundspeed_knots
end

function getHeading(unitName)
  local unit = findUnit(unitName)
  if not unit then
    return 0
  end

  local pos = unit:getPosition()
  -- pos is a table with two parts:
  -- pos.p = position (Vec3 with x, y, z)
  -- pos.x, pos.y, pos.z = orientation vectors

  -- The heading is the angle of the unit’s forward vector projected onto the XZ-plane.
  local heading = math.atan(pos.x.z, pos.x.x)

  heading = math.deg(heading)
  if heading < 0 then
    heading = heading + 360
  end

  return heading
end

local function getDistance2D(point1, point2)
  local dx = point1.x - point2.x
  local dz = point1.z - point2.z
  return math.sqrt(dx * dx + dz * dz)
end

function pointInPolygon(point, polygon)
  local inside = false
  local x, y = point.x, point.z -- DCS uses x/z for horizontal coordinates
  local j = #polygon

  for i = 1, #polygon do
    local xi, yi = polygon[i].x, polygon[i].y
    local xj, yj = polygon[j].x, polygon[j].y

    local intersect = ((yi > y) ~= (yj > y)) and
        (x < (xj - xi) * (y - yi) / (yj - yi) + xi)

    if intersect then
      inside = not inside
    end
    j = i
  end

  return inside
end

function pointInCircle(point, circlePoint, radius)
  local distance = getDistance2D(point, circlePoint)
  return distance <= radius
end

function isUnitInZone(unitName, zoneName)
  local unit = findUnit(unitName)
  local zone = findZone(zoneName)
  if unit and zone then
    local unitPosition = unit:getPoint()

    local z
    for _, zoneData in pairs(env.mission.triggers.zones) do
      if zoneData.name == zoneName then
        z = zoneData
      end
    end

    if z.verticies then
      return pointInPolygon(unitPosition, z.verticies)
    else
      return pointInCircle(unitPosition, zone.point, zone.radius)
    end
  end
  return false
end

function isUnitOutsideZone(unitName, zoneName)
  return not isUnitInZone(unitName, zoneName)
end

function isUnitInsideMovingZone(unitName, zoneUnitName, radius)
  local unit = findUnit(unitName)
  local targetUnit = findUnit(zoneUnitName)
  if unit and targetUnit then
    local distance = getDistance2D(unit:getPoint(), targetUnit:getPoint())
    return distance <= radius
  end
  return false
end

function isUnitOutsideMovingZone(unitName, zoneUnitName, radius)
  return not isUnitInsideMovingZone(unitName, zoneUnitName, radius)
end

function isPartOfGroupInZone(groupName, zoneName)
  local group = findGroup(groupName)
  if group then
    local units = group:getUnits()
    for _, unit in ipairs(units) do
      if isUnitInZone(unit:getName(), zoneName) then
        return true
      end
    end
  end
  return false
end

function allOfGroupInZone(groupName, zoneName)
  local group = findGroup(groupName)
  if group then
    local units = group:getUnits()
    for _, unit in ipairs(units) do
      if isUnitOutsideZone(unit:getName(), zoneName) then
        return false
      end
    end
    return true
  end
  return false
end

--- Schedules a sequence of delayed tasks to run over time.
--- Each task will be executed after a specified delay (in seconds).
--- The scheduler stops automatically after all tasks are complete.
--- @param tasks table List of scheduled tasks with:
---   delay: number - Time in seconds after start
---   func: function - The function to execute at the given delay
function scheduleTaskSequence(tasks)
  local startTime = timer.getTime()

  local function checkTasks(_, time)
    local anyRemaining = false

    for _, task in ipairs(tasks) do
      if task.delay and time - startTime >= task.delay then
        task.func()
        task.delay = nil    -- Mark as done
      elseif task.delay then
        anyRemaining = true -- At least one task is still pending
      end
    end

    -- Continue if there are tasks left; otherwise stop
    if anyRemaining then
      return time + 1
    else
      return nil -- Stop scheduling
    end
  end

  timer.scheduleFunction(checkTasks, nil, startTime + 1)
end

function scheduleTask(func, delay)
  scheduleTaskSequence({
    { delay = delay, func = func },
  })
end

function runInMission(luaCode)
  return net.dostring_in("mission", luaCode)
end

function isCockpitParamEqualTo(parameter, value)
  local command = string.format([[
      return tostring(
          c_cockpit_param_equal_to("%s", "%s")
      )
  ]], parameter, value)
  local output = runInMission(command)
  return output == "true"
end

function isCockpitParamInRange(parameter, minimum, maximum)
  local command = string.format([[
      return tostring(
          c_cockpit_param_in_range("%s", %f, %f)
      )
  ]], parameter, minimum, maximum)
  local output = runInMission(command)
  return output == "true"
end

function isCockpitArgumentInRange(argument, minimum, maximum)
  local command = string.format([[
      return tostring(
          c_argument_in_range(%d, %f, %f)
      )
  ]], argument, minimum, maximum)
  local output = runInMission(command)
  return output == "true"
end

function isCockpitArgumentEqualTo(argument, value)
  return isCockpitArgumentInRange(argument, value, value)
end

function listCockpitParams()
  return runInMission("return list_cockpit_params()")
end

function getCockpitParam(parameter)
  local allParams = listCockpitParams()
  local paramValue = allParams:match(parameter .. ":(%S+)")
  return tonumber(paramValue)
end

function startWaitUserResponse(flagContinue, flagBack)
  flagBack = flagBack or "999"
  local command = string.format([[
    return tostring(
      c_start_wait_for_user("%s", "%s")
    )
  ]], flagContinue, flagBack)
  return runInMission(command)
end

function stopWaitUserResponse()
  return runInMission("c_stop_wait_for_user()")
end

function endMission(winner, text, delay)
  text = text or ""
  delay = delay or 10
  local command = string.format([[
    return tostring(
      a_end_mission("%s", "%s", %d)
    )
  ]], winner, text, delay)
  return runInMission(command)
end
