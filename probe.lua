-- probe.lua v24 -- remote ayam/telur + isi AyamConfig. Read-only.
local RS = game:GetService("ReplicatedStorage")

print("[probe] === Remote berbau ayam/telur/ternak ===")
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
			if n:find("ayam", 1, true) or n:find("telur", 1, true) or n:find("ternak", 1, true) or n:find("tetas", 1, true) or n:find("kandang", 1, true) then
				hits[#hits + 1] = name .. " (" .. class .. ")"
			end
		end
		table.sort(hits)
		for _, h in ipairs(hits) do
			print("[probe] remote:", h)
		end
		print("[probe] total cocok:", #hits)
	end
end

print("[probe] === AyamConfig ===")
local m = RS:FindFirstChild("AyamConfig")
if m then
	local ok, cfg = pcall(require, m)
	if ok and type(cfg) == "table" then
		local function dump(t, prefix, depth)
			for k, v in pairs(t) do
				if type(v) == "table" and depth < 2 then
					print("[probe]", prefix .. tostring(k), "= {tabel}")
					dump(v, prefix .. tostring(k) .. ".", depth + 1)
				else
					print("[probe]", prefix .. tostring(k), "=", tostring(v))
				end
			end
		end
		dump(cfg, "", 0)
	else
		print("[probe] require AyamConfig gagal:", tostring(cfg))
	end
else
	print("[probe] AyamConfig tidak ada")
end
print("[probe] selesai.")
