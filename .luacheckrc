-- Architecture fitness function: only the outer layer may touch the WoW API.
-- Domain/ and the message translator get plain Lua 5.1 and nothing else, so a WoW call there fails CI.
std = "lua51"
max_line_length = 120

files["LootEnvy/Domain/"] = { std = "lua51" }
files["LootEnvy/Adapters/LootMessageTranslator.lua"] = { std = "lua51" }

files["LootEnvy/Adapters/WowGame.lua"] = {
  read_globals = {
    "DoEmote", "GetNumGroupMembers", "GetNumSubgroupMembers", "GetTime", "IsInRaid", "UnitName",
    "LOOT_ROLL_ALL_PASSED", "LOOT_ROLL_GREED_SELF", "LOOT_ROLL_NEED_SELF", "LOOT_ROLL_PASSED_SELF",
    "LOOT_ROLL_WON", "LOOT_ROLL_YOU_WON",
  },
}

files["LootEnvy/App.lua"] = {
  globals = { "LootEnvyDB", "SLASH_LOOTENVY1", "SlashCmdList" },
  read_globals = { "CreateFrame", "UnitExists", "UnitName" },
}
