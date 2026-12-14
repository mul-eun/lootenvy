local H = ...
local test = H.suite("App (with a fake game)")

local now, emotes, printed, handler, frame = 1000, {}, {}, nil, nil
local group, target = {}, nil

GetTime = function() return now end
print = function(s) printed[#printed + 1] = s end
DoEmote = function(token, unit) emotes[#emotes + 1] = { token = token, unit = unit } end
IsInRaid = function() return false end
GetNumGroupMembers = function() return #group end
GetNumSubgroupMembers = function() return #group end
UnitName = function(unit)
  if unit == "target" then return target end
  return group[tonumber(unit:match("%d+"))]
end
UnitExists = function(unit) return unit == "target" and target ~= nil end
CreateFrame = function()
  frame = { events = {} }
  function frame:RegisterEvent(e) self.events[e] = true end
  function frame:UnregisterEvent(e) self.events[e] = nil end
  function frame:SetScript(_, fn) handler = fn end
  return frame
end
SlashCmdList = {}
math.random = function() return 1 end

H.load({})
local function fire(event, ...) handler(frame, event, ...) end
local function loot(line) fire("CHAT_MSG_LOOT", line) end
local function slash(s) SlashCmdList.LOOTENVY(s) end

fire("ADDON_LOADED", "SomethingElse")
assert(LootEnvyDB == nil, "ignores other addons")
fire("ADDON_LOADED", "LootEnvy")

local SWORD = "[Sword]"
local function reset()
  H.wipe(emotes); H.wipe(printed); H.wipe(group); target = nil
  group[1], group[2] = "Grom", "Thrall"
  now = now + 1000
end

local function run(name, fn) test(name, function() reset(); fn() end) end

run("fills in default settings and stops listening for ADDON_LOADED", function()
  H.eq(LootEnvyDB.on, true); H.eq(LootEnvyDB.cooldown, 20)
  H.eq(frame.events.ADDON_LOADED, nil)
end)

run("sulks at the group member who won what you needed", function()
  loot("You have selected Need for: " .. SWORD)
  loot("Thrall won: " .. SWORD)
  H.eq(#emotes, 1); H.eq(emotes[1].token, "CRY"); H.eq(emotes[1].unit, "party2")
end)

run("finds cross-realm winners by their short name", function()
  loot("You have selected Need for: " .. SWORD)
  loot("Grom-Firemaw won: " .. SWORD)
  H.eq(emotes[1].unit, "party1")
end)

run("does nothing when you greeded, passed or won", function()
  loot("You have selected Greed for: " .. SWORD); loot("Grom won: " .. SWORD)
  loot("You passed on: [Axe]"); loot("Grom won: [Axe]")
  loot("You have selected Need for: [Mace]"); loot("You won: [Mace]")
  H.eq(#emotes, 0)
end)

run("a roll is only used once", function()
  loot("You have selected Need for: " .. SWORD)
  loot("Grom won: " .. SWORD)
  now = now + 60
  loot("Grom won: " .. SWORD)
  H.eq(#emotes, 1)
end)

run("old rolls are not held against anyone", function()
  loot("You have selected Need for: " .. SWORD)
  now = now + 301
  loot("Grom won: " .. SWORD)
  H.eq(#emotes, 0)
end)

run("cooldown between envies", function()
  loot("You have selected Need for: [A]"); loot("You have selected Need for: [B]")
  loot("Grom won: [A]"); loot("Grom won: [B]")
  H.eq(#emotes, 1, "second loss within 20 s")
end)

run("/lootenvy off and on", function()
  slash("off")
  loot("You have selected Need for: " .. SWORD); loot("Grom won: " .. SWORD)
  H.eq(#emotes, 0, "while off")
  slash("on")
  loot("You have selected Need for: " .. SWORD); loot("Grom won: " .. SWORD)
  H.eq(#emotes, 1, "back on")
end)

run("/lootenvy cooldown changes and validates the setting", function()
  slash("cooldown 5"); H.eq(LootEnvyDB.cooldown, 5)
  slash("cooldown -1"); H.eq(LootEnvyDB.cooldown, 5, "rejects negative")
  slash("cooldown 20")
end)

run("/lootenvy test sulks at your target; unknown commands show help", function()
  target = "Grom"
  slash("test")
  H.eq(#emotes, 1)
  slash("tset")
  H.eq(LootEnvyDB.on, true)
  assert(#printed > 1, "printed help")
end)
