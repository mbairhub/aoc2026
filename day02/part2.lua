local dir = arg[0]:match("^(.*/)") or "./"
local file = arg[1] or (dir .. "input.txt")
local input = assert(io.open(file), "cannot open " .. file):read("a")

local idx = { r = 0, o = 1, y = 2, g = 3, b = 4, v = 5 }

local counts, n = {}, 0
for color in input:gmatch("%a") do
  local t = assert(idx[color], "unknown color: " .. color)
  counts[t] = (counts[t] or 0) + 1
  n = n + 1
end

local pos, total = 0, 0
for _ = 1, n do
  local bestColor, bestDist
  for c = 0, 5 do
    local left = counts[c]
    if left and left > 0 then
      local dist = (c - pos) % 6
      if dist == 0 then dist = 6 end
      if not bestDist or dist > bestDist then
        bestColor, bestDist = c, dist
      end
    end
  end
  counts[bestColor] = counts[bestColor] - 1
  total = total + bestDist
  pos = pos + bestDist
end

print(total)
