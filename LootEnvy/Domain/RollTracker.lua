local _, ns = ...

local RollTracker = {}
RollTracker.__index = RollTracker

function RollTracker.new(maxAgeSeconds)
  return setmetatable({ maxAge = maxAgeSeconds, rolls = {} }, RollTracker)
end

function RollTracker:record(item, roll, now)
  self.rolls[item] = { roll = roll, at = now }
end

function RollTracker:rollFor(item, now)
  local entry = self.rolls[item]
  if entry and now - entry.at <= self.maxAge then return entry.roll end
  return nil
end

function RollTracker:forget(item)
  self.rolls[item] = nil
end

function RollTracker:forgetExpired(now)
  for item, entry in pairs(self.rolls) do
    if now - entry.at > self.maxAge then self.rolls[item] = nil end
  end
end

ns.RollTracker = RollTracker
