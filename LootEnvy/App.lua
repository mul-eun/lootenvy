local ADDON, ns = ...

local DEFAULTS = { on = true, cooldown = 20 }
local ROLL_MEMORY_SECONDS = 300

local game = ns.WowGame
local Event = ns.LootEvent
local tracker = ns.RollTracker.new(ROLL_MEMORY_SECONDS)
local translate
local db
local lastEnvyAt, lastEmote = -math.huge, nil

local function envyAt(winner)
  local emote = ns.EnvyPolicy.chooseEmote(lastEmote, game.randomIndex)
  lastEnvyAt, lastEmote = game.now(), emote
  game.emote(emote, winner and game.unitNamed(winner))
end

local onLootEvent = {}

onLootEvent[Event.MY_ROLL] = function(event)
  tracker:record(event.item, event.roll, game.now())
end

onLootEvent[Event.OTHER_WON] = function(event)
  local now = game.now()
  local envious = ns.EnvyPolicy.isEnvious({
    enabled = db.on,
    myRoll = tracker:rollFor(event.item, now),
    now = now,
    lastEnvyAt = lastEnvyAt,
    cooldown = db.cooldown,
  })
  tracker:forget(event.item)
  if envious then envyAt(event.winner) end
end

onLootEvent[Event.I_WON] = function(event) tracker:forget(event.item) end
onLootEvent[Event.ALL_PASSED] = function(event) tracker:forget(event.item) end

local handlers = {}

function handlers.ADDON_LOADED(frame, name)
  if name ~= ADDON then return end
  LootEnvyDB = LootEnvyDB or {}
  for key, value in pairs(DEFAULTS) do
    if LootEnvyDB[key] == nil then LootEnvyDB[key] = value end
  end
  db = LootEnvyDB
  translate = ns.newLootMessageTranslator(game.lootFormats())
  frame:UnregisterEvent("ADDON_LOADED")
end

function handlers.CHAT_MSG_LOOT(_, message)
  local event = translate(message)
  if not event then return end
  onLootEvent[event.kind](event)
  tracker:forgetExpired(game.now())
end

local frame = CreateFrame("Frame")
for event in pairs(handlers) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function(self, event, ...) handlers[event](self, ...) end)

local commands = {}

function commands.on() db.on = true; game.say("on") end
function commands.off() db.on = false; game.say("off") end
function commands.test() envyAt(UnitExists("target") and UnitName("target") or nil) end

function commands.cooldown(arg)
  local seconds = tonumber(arg)
  if not seconds or seconds < 0 then
    return game.say(("cooldown is %ds. Change it with /lootenvy cooldown <seconds>"):format(db.cooldown))
  end
  db.cooldown = math.floor(seconds)
  game.say(("cooldown set to %ds"):format(db.cooldown))
end

local function help()
  game.say((db.on and "is on" or "is off") .. (", at most once every %ds"):format(db.cooldown))
  print("  /lootenvy on | off")
  print("  /lootenvy test: sulk at your target right now")
  print("  /lootenvy cooldown <seconds>")
end

SLASH_LOOTENVY1 = "/lootenvy"
SlashCmdList.LOOTENVY = function(message)
  local command, arg = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
  local run = commands[command]
  if run then run(arg) else help() end
end
