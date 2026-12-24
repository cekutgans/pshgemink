-- probe.lua v52 -- minta state tempa: TempaBuka + aksi poll. Read-only-ish, pendek.
local RS = game:GetService("ReplicatedStorage")
local aksi, state, buka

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
			local ok4, b = pcall(getter, "TempaBuka")
			if ok4 and typeof(b) == "Instance" then buka = b end
		end
	end
end

local function ringkas(s)
	if type(s) ~= "table" then
		print("[probe] state bukan tabel:", tostring(s))
		return
	end
	local isi = 0
	if type(s.antrian) == "table" and type(s.antrian.Meja) == "table" then
		for _ in pairs(s.antrian.Meja) do
			isi = isi + 1
		end
	end
	print("[probe] state: antrian Meja isi", isi, "| slot", tostring(type(s.slot) == "table" and s.slot.Meja), "| now", tostring(s.now))
end

if state and state:IsA("RemoteEvent") then
	state.OnClientEvent:Connect(ringkas)
	print("[probe] dengerin TempaState...")
end

if buka then
	print("[probe] TempaBuka class:", buka.ClassName)
	if buka:IsA("RemoteEvent") then
		buka:FireServer()
		print("[probe] TempaBuka FireServer terkirim")
	elseif buka:IsA("RemoteFunction") then
		local ok, res = pcall(function() return buka:InvokeServer() end)
		print("[probe] TempaBuka Invoke ok:", tostring(ok), "hasil type:", type(res))
		ringkas(res)
	end
end

task.wait(2)
if aksi then
	for _, nama in ipairs({ "poll", "state", "buka", "cek" }) do
		local ok, res = pcall(function()
			return aksi:InvokeServer({ aksi = nama })
		end)
		local parts = {}
		if type(res) == "table" then
			for k, v in pairs(res) do
				if type(v) ~= "table" then
					parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
				else
					parts[#parts + 1] = tostring(k) .. "={...}"
				end
			end
		else
			parts[1] = tostring(res)
		end
		print("[probe] aksi", nama, "| ok:", tostring(ok), "| hasil:", table.concat(parts, ", "))
		task.wait(1)
	end
end
print("[probe] selesai, screenshot hasilnya.")
