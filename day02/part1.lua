local dir = arg[0]:match("^(.*/)") or "./"
local file = arg[1] or (dir .. "input.txt")
local input = assert(io.open(file), "cannot open " .. file):read("a")

local idx = { r = 0, o = 1, y = 2, g = 3, b = 4, v = 5 }

local pos, total = 0, 0
for color in input:gmatch("%a") do
  local target = assert(idx[color], "unknown color: " .. color)
  local dist = (target - pos) % 6
  if dist == 0 then dist = 6 end
  total = total + dist
  pos = pos + dist
end

print(total)
