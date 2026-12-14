local _, ns = ...

local Event = ns.LootEvent

local TEXT, NUMBER = "\1", "\2"

local function toPattern(format)
  local marked = format:gsub("%%%d%$s", TEXT):gsub("%%s", TEXT):gsub("%%%d%$d", NUMBER):gsub("%%d", NUMBER)
  local escaped = marked:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
  return "^" .. escaped:gsub(TEXT, "(.+)"):gsub(NUMBER, "(%%d+)") .. "$"
end

-- formats: the game's loot roll message templates (see WowGame.lootFormats).
-- Order matters: "You won: %s" must be tried before "%s won: %s".
function ns.newLootMessageTranslator(formats)
  local rules = {
    { formats.YOU_WON, function(item) return { kind = Event.I_WON, item = item } end },
    { formats.OTHER_WON, function(winner, item) return { kind = Event.OTHER_WON, winner = winner, item = item } end },
    { formats.ALL_PASSED, function(item) return { kind = Event.ALL_PASSED, item = item } end },
    { formats.NEED_SELF, function(item) return { kind = Event.MY_ROLL, roll = ns.Roll.NEED, item = item } end },
    { formats.GREED_SELF, function(item) return { kind = Event.MY_ROLL, roll = ns.Roll.GREED, item = item } end },
    { formats.PASS_SELF, function(item) return { kind = Event.MY_ROLL, roll = ns.Roll.PASS, item = item } end },
  }
  local compiled = {}
  for _, rule in ipairs(rules) do
    if rule[1] then compiled[#compiled + 1] = { pattern = toPattern(rule[1]), build = rule[2] } end
  end

  return function(message)
    for _, rule in ipairs(compiled) do
      local a, b = message:match(rule.pattern)
      if a then return rule.build(a, b) end
    end
    return nil
  end
end
