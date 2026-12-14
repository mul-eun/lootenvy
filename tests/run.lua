local root = (arg[0]:match("(.*/)tests/") or "./")
local H = dofile(root .. "tests/helpers.lua")

for _, spec in ipairs({ "architecture_spec", "domain_spec", "translator_spec", "app_spec" }) do
  assert(loadfile(root .. "tests/" .. spec .. ".lua"))(H)
end

io.write(("\n%d passed, %d failed\n"):format(H.passed, H.failed))
os.exit(H.failed == 0 and 0 or 1)
