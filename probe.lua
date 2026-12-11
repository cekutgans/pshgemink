-- probe.lua v13 -- cari remote pegang via RemoteRegistry + kandidat RemoteFunction.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")

local function heldSeed()
	local char = plr.Character
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") and ch:GetAttribute("IsSeed") then
				return tostring(ch:GetAttribute("PlantType"))
			end
		end
	end
	return nil
end
local targetSeed = "Jeruk"
if heldSeed() == "Jeruk" then
	targetSeed = "Kentang"
end
print("[probe] Bibit kepegang sekarang:", tostring(heldSeed()), "| target tes:", targetSeed)
local function checkTool(label)
	task.wait(0.8)
	if heldSeed() == targetSeed then
		print("[probe]", label, "BERHASIL kepegang:", targetSeed)
		return true
	end
	return false
end

local function invokeTimeout(remote, ...)
	local args = { ... }
	local done, ok, res = false, nil, nil
	task.spawn(function()
		ok, res = pcall(function()
			return remote:InvokeServer(table.unpack(args))
		end)
		done = true
	end)
	local t = 0
	while not done and t < 2 do
		task.wait(0.1)
		t = t + 0.1
	end
	if not done then
		return false, "TIMEOUT"
	end
	return ok, res
end

print("[probe] === RemoteRegistry ===")
local known = {}
local reg = RS:FindFirstChild("RemoteRegistry")
local getter = nil
if reg then
	local ok, mod = pcall(require, reg)
	print("[probe] require RemoteRegistry:", ok and type(mod) or ("ERROR " .. tostring(mod)))
	if ok and type(mod) == "table" then
		for k, v in pairs(mod) do
			if typeof(v) == "Instance" then
				known[v] = tostring(k)
				print("[probe] registry:", tostring(k), "=", v.ClassName, v:GetFullName())
			else
				print("[probe] registry key:", tostring(k), "=", type(v))
			end
		end
		getter = mod.get or mod.cari
		if getter and getupvalues then
			local ok2, ups = pcall(getupvalues, getter)
			if ok2 and ups then
				for _, up in ipairs(ups) do
					if type(up) == "table" then
						for k, v in pairs(up) do
							if typeof(v) == "Instance" then
								if not known[v] then
									known[v] = tostring(k)
									print("[probe] registry(upvalue):", tostring(k), "=", v.ClassName, v:GetFullName())
								end
							end
						end
					end
				end
			end
		end
	end
else
	print("[probe] RemoteRegistry tidak ada di RS")
end

if getter then
	print("[probe] === Coba nama remote pegang via getter ===")
	for _, name in ipairs({ "Pegang", "TasAksi", "Tas", "Inventory", "ItemAksi", "PegangItem", "Equip", "Hotbar", "SlotAksi", "Ambil", "Pakai" }) do
		local ok, res = pcall(getter, name)
		if ok and typeof(res) == "Instance" then
			print("[probe] getter", name, "=", res.ClassName, res:GetFullName())
			known[res] = name
		end
	end
end

print("[probe] === Kandidat RemoteFunction di folder rc* ===")
local candidates = {}
for _, ch in ipairs(RS:GetChildren()) do
	if ch.Name:match("^rc%x+$") then
		print("[probe] folder:", ch:GetFullName(), "anak:", #ch:GetChildren())
		for _, d in ipairs(ch:GetChildren()) do
			if d:IsA("RemoteFunction") then
				print("[probe]  RF:", d.Name, known[d] and ("(registry: " .. known[d] .. ")") or "(belum dikenal)")
				if not known[d] then
					candidates[#candidates + 1] = d
				end
			end
		end
	end
end
print("[probe] kandidat belum dikenal:", #candidates)

print("[probe] === Tes invoke pegang ke kandidat ===")
local tried = 0
for _, rf in ipairs(candidates) do
	tried = tried + 1
	if tried > 30 then
		print("[probe] berhenti di 30 kandidat")
		break
	end
	local ok, res = invokeTimeout(rf, "pegang", "bibit:" .. targetSeed)
	print("[probe] invoke", rf.Name, "->", ok and tostring(res) or ("ERROR " .. tostring(res)))
	if checkTool(rf.Name .. ":") then
		print("[probe] REMOTE PEGANG KETEMU:", rf:GetFullName())
		break
	end
end
print("[probe] selesai.")
