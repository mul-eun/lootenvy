local _, ns = ...

local EnvyPolicy = {}

-- situation: { enabled, myRoll, now, lastEnvyAt, cooldown }
function EnvyPolicy.isEnvious(situation)
  if not situation.enabled then return false end
  if situation.myRoll ~= ns.Roll.NEED then return false end
  return situation.now - situation.lastEnvyAt >= situation.cooldown
end

function EnvyPolicy.chooseEmote(previous, randomIndex)
  local emotes = ns.ENVY_EMOTES
  local index = randomIndex(#emotes)
  if emotes[index] == previous and #emotes > 1 then index = index % #emotes + 1 end
  return emotes[index]
end

ns.EnvyPolicy = EnvyPolicy
