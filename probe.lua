-- probe.lua v25 -- remote ayam saja + struktur kandang ayam. Read-only, output pendek.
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
			if n:find("ayam", 1, true) or n:find("telur", 1, true) or n:find("ternak", 1, true) or n:find("tetas", 1, true) or n:find("kandang", 1, true) then
				hits[#hits + 1] = name .. " (" .. class .. ")"
			end
		end
		table.sort(hits)
		print("[probe] remote cocok:", table.concat(hits, ", "))
	end
end

print("[probe] === Kandang ayam di workspace ===")
local shown = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d.Name:find("KandangAyam", 1, true) and shown < 6 then
		shown = shown + 1
		local attrs = {}
		for k, v in pairs(d:GetAttributes()) do
			attrs[#attrs + 1] = k .. "=" .. tostring(v)
		end
		print("[probe]", d.ClassName, d:GetFullName(), "| attr:", table.concat(attrs, ", "))
		for _, ch in ipairs(d:GetDescendants()) do
			if ch:IsA("ProximityPrompt") then
				print("[probe]   prompt:", ch:GetFullName(), "|", ch.ActionText, "/", ch.ObjectText)
			end
		end
	end
end
print("[probe] total kandang ditampilkan:", shown)
print("[probe] selesai.")
