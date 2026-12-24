-- probe.lua v37 -- item papan/asah di GameConfig + remote & prompt olah. Read-only, pendek.
local RS = game:GetService("ReplicatedStorage")

local gc = RS:FindFirstChild("GameConfig")
if gc then
	local ok, cfg = pcall(require, gc)
	if ok and type(cfg) == "table" and type(cfg.Items) == "table" then
		for id, item in pairs(cfg.Items) do
			local s = (tostring(id) .. " " .. tostring(type(item) == "table" and (item.nama or item.name or item.label) or item)):lower()
			if s:find("papan", 1, true) or s:find("asah", 1, true) or s:find("kayu", 1, true) or s:find("batu", 1, true) then
				local parts = {}
				if type(item) == "table" then
					for k, v in pairs(item) do
						if type(v) ~= "table" and type(v) ~= "function" then
							parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
						end
					end
				end
				print("[probe] item", tostring(id), ":", table.concat(parts, ", "))
			end
		end
	end
end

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
			if n:find("olah", 1, true) or n:find("papan", 1, true) or n:find("asah", 1, true) or n:find("gergaji", 1, true) then
				hits[#hits + 1] = name .. " (" .. class .. ")"
			end
		end
		table.sort(hits)
		print("[probe] remote cocok:", table.concat(hits, ", "))
	end
end

local shown = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local t = (d.ActionText .. " " .. d.ObjectText):lower()
		if t:find("olah", 1, true) or t:find("papan", 1, true) or t:find("asah", 1, true) or t:find("gergaji", 1, true) then
			shown = shown + 1
			if shown <= 15 then
				print("[probe] prompt:", d.ActionText, "/", d.ObjectText, "| di:", d:GetFullName())
			end
		end
	end
end
print("[probe] total prompt cocok:", shown)
print("[probe] selesai.")
