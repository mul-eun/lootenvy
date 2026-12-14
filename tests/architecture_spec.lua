local H = ...
local test = H.suite("Architecture (dependencies point inward)")

local LAYER_OF = {
  ["Domain/"] = 1,
  ["Adapters/LootMessageTranslator.lua"] = 2,
  ["Adapters/WowGame.lua"] = 2,
  ["App.lua"] = 3,
}

local PROVIDED_BY = {
  Roll = "Domain/", LootEvent = "Domain/", ENVY_EMOTES = "Domain/",
  RollTracker = "Domain/", EnvyPolicy = "Domain/",
  newLootMessageTranslator = "Adapters/LootMessageTranslator.lua",
  WowGame = "Adapters/WowGame.lua",
}

local function layerOf(file)
  for prefix, layer in pairs(LAYER_OF) do
    if file:sub(1, #prefix) == prefix then return layer, prefix end
  end
  error("file in no layer: " .. file)
end

local function read(file)
  local handle = assert(io.open(H.root .. "LootEnvy/" .. file))
  local text = handle:read("*a")
  handle:close()
  return text
end

for _, file in ipairs(H.tocFiles()) do
  test(file, function()
    local layer, home = layerOf(file)
    for name in read(file):gmatch("ns%.([%w_]+)") do
      local provider = PROVIDED_BY[name]
      assert(provider, "uses unknown ns." .. name .. ": add it to PROVIDED_BY")
      local providerLayer = layerOf(provider)
      local sameModule = provider == home or provider == file
      assert(sameModule or providerLayer < layer,
        ("ns.%s lives in %s (layer %d) but %s is layer %d"):format(name, provider, providerLayer, file, layer))
    end
  end)
end
