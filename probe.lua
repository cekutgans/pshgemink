-- probe.lua v50 -- dengar TempaState + antre 1 papan, lihat status antrean. Dekat meja.
local RS = game:GetService("ReplicatedStorage")
local aksi, state

local reg = RS:FindFirstChild("RemoteRegistry")
if reg then
	local ok, mod = pcall(require, reg)
	if ok and type(mod) == "table" then
		local getter = mod.get or mod.cari
		if getter then
			local ok2, r = pcall(getter, "TempaAksi")
			if ok2 and typeof(r) == "Instance" then aksi = r end
			local ok3, s = pcall(getter, "TempaState")
			if ok3 and typeof(s) == "Instance" then state = s end
		end
	end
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

if state and state:IsA("RemoteEvent") then
	state.OnClientEvent:Connect(function(...)
		local args = { ... }
		for i, a in ipairs(args) do
			dump("state" .. i, a, 0)
		end
	end)
	print("[probe] dengerin TempaState...")
else
	print("[probe] TempaState bukan RemoteEvent:", tostring(state))
end

if aksi then
	task.wait(1)
	local ok, res = pcall(function()
		return aksi:InvokeServer({ aksi = "antre", jumlah = 1, resep = "PapanKayu" })
	end)
	print("[probe] antre ok:", tostring(ok))
	dump("hasil", res, 0)
end

print("[probe] tunggu antrean jalan, screenshot pas ada state baru / pas selesai.")
