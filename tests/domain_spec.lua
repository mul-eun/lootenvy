local H = ...
local ns = H.load({}, "Domain/EnvyPolicy.lua")
local test = H.suite("Domain")

local function situation(overrides)
  local s = { enabled = true, myRoll = ns.Roll.NEED, now = 100, lastEnvyAt = 0, cooldown = 20 }
  for k, v in pairs(overrides or {}) do s[k] = v end
  return s
end

test("envious when you needed and the cooldown has passed", function()
  H.eq(ns.EnvyPolicy.isEnvious(situation()), true)
end)

test("not envious about greed, pass or items you never rolled on", function()
  H.eq(ns.EnvyPolicy.isEnvious(situation({ myRoll = ns.Roll.GREED })), false, "greed")
  H.eq(ns.EnvyPolicy.isEnvious(situation({ myRoll = ns.Roll.PASS })), false, "pass")
  H.eq(ns.EnvyPolicy.isEnvious(situation({ myRoll = false })), false, "no roll")
end)

test("not envious while disabled or on cooldown", function()
  H.eq(ns.EnvyPolicy.isEnvious(situation({ enabled = false })), false, "disabled")
  H.eq(ns.EnvyPolicy.isEnvious(situation({ lastEnvyAt = 90 })), false, "10 s ago")
  H.eq(ns.EnvyPolicy.isEnvious(situation({ lastEnvyAt = 80 })), true, "exactly 20 s ago")
end)

test("never picks the same emote twice in a row", function()
  local always = function() return 1 end
  local first = ns.EnvyPolicy.chooseEmote(nil, always)
  local second = ns.EnvyPolicy.chooseEmote(first, always)
  H.eq(first, ns.ENVY_EMOTES[1]); H.eq(second, ns.ENVY_EMOTES[2])
end)

test("tracker remembers a roll until it expires or is forgotten", function()
  local tracker = ns.RollTracker.new(300)
  tracker:record("[Sword]", ns.Roll.NEED, 0)
  H.eq(tracker:rollFor("[Sword]", 300), ns.Roll.NEED, "at 300 s")
  H.eq(tracker:rollFor("[Sword]", 301), nil, "after 300 s")
  tracker:forget("[Sword]")
  H.eq(tracker:rollFor("[Sword]", 0), nil, "forgotten")
end)

test("tracker drops expired rolls", function()
  local tracker = ns.RollTracker.new(300)
  tracker:record("[Old]", ns.Roll.NEED, 0)
  tracker:record("[New]", ns.Roll.NEED, 200)
  tracker:forgetExpired(400)
  H.eq(tracker.rolls["[Old]"], nil); H.eq(tracker.rolls["[New]"].roll, ns.Roll.NEED)
end)
