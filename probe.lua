-- probe.lua v48 -- recorder TempaAksi: catat olah papan/batu manual. Pass-through.
local RS = game:GetService("ReplicatedStorage")
local remote

local reg = RS:FindFirstChild("RemoteRegistry")
if reg then
	local ok, mod = pcall(require, reg)
	if ok and type(mod) == "table" then
		local getter = mod.get or mod.cari
		if getter then
			local ok2, r = pcall(getter, "TempaAksi")
			if ok2 and typeof(r) == "Instance" then
				remote = r
			end
		end
	end
end

if not remote then
	print("[probe] Remote TempaAksi tidak ketemu.")
	return
end

print("[probe] TempaAksi:", remote:GetFullName())
print("[probe] Recorder aktif. Sekarang olah papan kayu manual, lalu batu asah manual.")

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
	local method = getnamecallmethod()
	if self == remote and method == "InvokeServer" then
		local args = { ... }
		local parts = {}
		for i, a in ipairs(args) do
			parts[i] = typeof(a) .. ":" .. tostring(a)
		end
		local result = oldNamecall(self, ...)
		local rparts = {}
		if type(result) == "table" then
			for k, v in pairs(result) do
				if type(v) ~= "table" then
					rparts[#rparts + 1] = tostring(k) .. "=" .. tostring(v)
				end
			end
		end
		print("[probe] TempaAksi args:", table.concat(parts, ", "), "| hasil:", table.concat(rparts, ", "))
		return result
	end
	return oldNamecall(self, ...)
end)

print("[probe] Selesai pasang recorder. Habis olah, screenshot, lalu rejoin biar recorder bersih.")
