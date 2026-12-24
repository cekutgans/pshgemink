-- probe.lua v47 -- remote tempa + isi TempaConfig.Stasiun. Read-only, pendek.
local RS = game:GetService("ReplicatedStorage")

local reg = RS:FindFirstChild("RemoteRegistry")
if reg then
	local ok, mod = pcall(require, reg)
	if ok and type(mod) == "table" then
		local names = {}
		local function collect(t)
			for k, v in pairs(t) do
				if typeof(v) == "Instance" then
					names[tostring(k)] = v.ClassName
				end
			end
		end
		collect(mod)
		local getter = mod.get or mod.cari
		if getter and getupvalues then
			local ok2, ups = pcall(getupvalues, getter)
			if ok2 and ups then
				for _, up in ipairs(ups) do
					if type(up) == "table" then
						collect(up)
					end
				end
			end
		end
		local hits = {}
		for name, class in pairs(names) do
			local n = name:lower()
			if n:find("tempa", 1, true) or n:find("olah", 1, true) or n:find("meja", 1, true) then
				hits[#hits + 1] = name .. " (" .. class .. ")"
			end
		end
		table.sort(hits)
		print("[probe] remote:", table.concat(hits, ", "))
	end
end

local cfg = require(RS:WaitForChild("TempaConfig"))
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
dump("Stasiun", cfg.Stasiun, 0)
print("[probe] selesai.")
