-- probe.lua v49 -- recorder TempaAksi, bongkar isi tabel argumen. Pass-through.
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

local function dump(label, t, depth)
	if type(t) ~= "table" then
		print("[probe]", label, "=", typeof(t) .. ":" .. tostring(t))
		return
	end
	for k, v in pairs(t) do
		if type(v) == "table" and depth < 2 then
			dump(label .. "." .. tostring(k), v, depth + 1)
		else
			print("[probe]", label .. "." .. tostring(k), "=", typeof(v) .. ":" .. tostring(v))
		end
	end
end

print("[probe] Recorder TempaAksi aktif. Olah papan manual, lalu batu manual.")

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
	local method = getnamecallmethod()
	if self == remote and method == "InvokeServer" then
		local args = { ... }
		for i, a in ipairs(args) do
			dump("arg" .. i, a, 0)
		end
		local result = oldNamecall(self, ...)
		dump("hasil", result, 0)
		return result
	end
	return oldNamecall(self, ...)
end)

print("[probe] Selesai pasang recorder. Habis olah, screenshot, lalu rejoin.")
