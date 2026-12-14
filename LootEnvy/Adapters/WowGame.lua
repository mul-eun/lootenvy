local _, ns = ...

local WowGame = {}

function WowGame.now() return GetTime() end

function WowGame.randomIndex(count) return math.random(count) end

function WowGame.say(message) print("|cff7FC97FLootEnvy|r " .. message) end

function WowGame.lootFormats()
  return {
    YOU_WON = LOOT_ROLL_YOU_WON or "You won: %s",
    OTHER_WON = LOOT_ROLL_WON or "%s won: %s",
    ALL_PASSED = LOOT_ROLL_ALL_PASSED or "Everyone passed on: %s",
    NEED_SELF = LOOT_ROLL_NEED_SELF or "You have selected Need for: %s",
    GREED_SELF = LOOT_ROLL_GREED_SELF or "You have selected Greed for: %s",
    PASS_SELF = LOOT_ROLL_PASSED_SELF or "You passed on: %s",
  }
end

local function groupUnits()
  local units = {}
  if IsInRaid() then
    for i = 1, GetNumGroupMembers() do units[#units + 1] = "raid" .. i end
  else
    for i = 1, GetNumSubgroupMembers() do units[#units + 1] = "party" .. i end
  end
  return units
end

function WowGame.unitNamed(name)
  local shortName = name:match("^[^-]+")
  for _, unit in ipairs(groupUnits()) do
    if UnitName(unit) == shortName then return unit end
  end
  return nil
end

function WowGame.emote(token, unit) DoEmote(token, unit) end

ns.WowGame = WowGame
