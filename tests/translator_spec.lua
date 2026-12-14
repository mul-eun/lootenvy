local H = ...
local ns = H.load({}, "Adapters/LootMessageTranslator.lua")
local test = H.suite("Loot message translator")

local ENGLISH = {
  YOU_WON = "You won: %s",
  OTHER_WON = "%s won: %s",
  ALL_PASSED = "Everyone passed on: %s",
  NEED_SELF = "You have selected Need for: %s",
  GREED_SELF = "You have selected Greed for: %s",
  PASS_SELF = "You passed on: %s",
}
local LINK = "|cff1eff00|Hitem:2232::::::::25:::::::|h[Dark Runner Boots]|h|r"
local translate = ns.newLootMessageTranslator(ENGLISH)

test("your own Need, Greed and Pass", function()
  local e = translate("You have selected Need for: " .. LINK)
  H.eq(e.kind, ns.LootEvent.MY_ROLL); H.eq(e.roll, ns.Roll.NEED); H.eq(e.item, LINK)
  H.eq(translate("You have selected Greed for: " .. LINK).roll, ns.Roll.GREED)
  H.eq(translate("You passed on: " .. LINK).roll, ns.Roll.PASS)
end)

test("someone else won", function()
  local e = translate("Grom won: " .. LINK)
  H.eq(e.kind, ns.LootEvent.OTHER_WON); H.eq(e.winner, "Grom"); H.eq(e.item, LINK)
end)

test("'You won' is not read as a player called 'You'", function()
  H.eq(translate("You won: " .. LINK).kind, ns.LootEvent.I_WON)
end)

test("everyone passed", function()
  H.eq(translate("Everyone passed on: " .. LINK).kind, ns.LootEvent.ALL_PASSED)
end)

test("other loot lines are ignored", function()
  H.eq(translate("You receive loot: " .. LINK), nil)
  H.eq(translate("Need Roll - 87 for " .. LINK .. " by Grom"), nil)
end)

test("works with positional templates and pattern characters", function()
  local german = ns.newLootMessageTranslator({ OTHER_WON = "%1$s gewinnt: %2$s (Bedarf)." })
  local e = german("Grom gewinnt: " .. LINK .. " (Bedarf).")
  H.eq(e.winner, "Grom"); H.eq(e.item, LINK)
end)
