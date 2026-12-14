local H = {}

H.root = (arg[0]:match("(.*/)tests/") or "./")

function H.tocFiles()
  local files = {}
  for line in io.lines(H.root .. "LootEnvy/LootEnvy.toc") do
    if line:match("%.lua%s*$") then files[#files + 1] = line:gsub("%s+$", ""):gsub("\\", "/") end
  end
  return files
end

function H.load(ns, upTo)
  for _, file in ipairs(H.tocFiles()) do
    assert(loadfile(H.root .. "LootEnvy/" .. file))("LootEnvy", ns)
    if file == upTo then break end
  end
  return ns
end

function H.wipe(t) for k in pairs(t) do t[k] = nil end return t end

function H.eq(actual, expected, message)
  if actual ~= expected then
    error((message and message .. ": " or "") .. "expected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
  end
end

H.passed, H.failed = 0, 0

function H.suite(name)
  io.write("\n", name, "\n")
  return function(testName, fn)
    local ok, err = pcall(fn)
    if ok then H.passed = H.passed + 1; io.write("  ok   ", testName, "\n")
    else H.failed = H.failed + 1; io.write("  FAIL ", testName, ": ", tostring(err), "\n") end
  end
end

return H
