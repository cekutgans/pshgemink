-- probe.lua v45 -- isi TempaConfig.Resep + Produk yang papan/asah. Read-only, pendek.
local RS = game:GetService("ReplicatedStorage")
local mod = require(RS:WaitForChild("TempaConfig"))

local function dump(label, t, depth)
	if type(t) ~= "table" then
		print("[probe]", label, "=", tostring(t))
		return
	end
	for k, v in pairs(t) do
		if type(v) == "table" and depth < 2 then
			dump(label .. "." .. tostring(k), v, depth + 1)
		elseif type(v) ~= "function" then
			print("[probe]", label .. "." .. tostring(k), "=", tostring(v))
		end
	end
end

for _, key in ipairs({ "Resep", "Produk", "Stasiun" }) do
	local t = mod[key]
	print("[probe] ===", key, type(t))
	if type(t) == "table" then
		for k, v in pairs(t) do
			local s = tostring(k):lower()
			local hit = s:find("papan", 1, true) or s:find("asah", 1, true)
			if not hit and type(v) == "table" then
				for k2, v2 in pairs(v) do
					local s2 = (tostring(k2) .. "=" .. tostring(v2)):lower()
					if s2:find("papan", 1, true) or s2:find("asah", 1, true) then
						hit = true
						break
					end
				end
			end
			if hit then
				dump(key .. "." .. tostring(k), v, 1)
			end
		end
	end
end
print("[probe] selesai.")
