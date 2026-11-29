local line = io.read("*l")
if not line then return end
local s, e = string.find(line, " ", 1, true)
local op, arg
if s then op, arg = string.sub(line, 1, s - 1), string.sub(line, s + 1) else op, arg = line, "" end

local function rot13(s)
  return (s:gsub("[%a]", function(c)
    local b = string.byte(c)
    local base = b < 91 and 65 or 97
    return string.char(base + (b - base + 13) % 26)
  end))
end
local function prime(n)
  if n < 2 then return false end
  if n < 4 then return true end
  if n % 2 == 0 then return false end
  local i = 3
  while i * i <= n do if n % i == 0 then return false end; i = i + 2 end
  return true
end
local r
if op == "echo" then r = arg
elseif op == "upper" then r = string.upper(arg)
elseif op == "lower" then r = string.lower(arg)
elseif op == "reverse" then r = string.reverse(arg)
elseif op == "palindrome" then r = (arg == string.reverse(arg)) and "true" or "false"
elseif op == "rot13" then r = rot13(arg)
elseif op == "words" then local c = 0; for _ in arg:gmatch("%S+") do c = c + 1 end; r = tostring(c)
elseif op == "fib" then local a, b, n = 0, 1, tonumber(arg) or 0; for _ = 1, n do a, b = b, a + b end; r = string.format("%.0f", a)
elseif op == "prime" then r = prime(tonumber(arg) or 0) and "true" or "false"
elseif op == "fact" then local x, n = 1, tonumber(arg) or 0; for i = 2, n do x = x * i end; r = string.format("%.0f", x)
elseif op == "sum" then local t = 0; for p in arg:gmatch("[^,]+") do t = t + (tonumber(p) or 0) end; r = tostring(t)
elseif op == "sort" then local v = {}; for p in arg:gmatch("[^,]+") do v[#v+1] = tonumber(p) or 0 end; table.sort(v); r = table.concat(v, ",")
else r = "ERROR: unknown op" end
print(r)
