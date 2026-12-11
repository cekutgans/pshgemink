-- probe.lua v14 -- bahan pakan (Jagung) di tas + tes pegang via TasPegang.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")

print("[probe] === Isi tas (ToolName) ===")
local n = 0
if bp then
	for _, d in ipairs(bp:GetDescendants()) do
		if d.Name == "ToolName" and (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
			n = n + 1
			if n <= 40 then
				print("[probe] item:", d.Text)
			end
		end
	end
end
print("[probe] total item tampil:", n)

local function resolveTasPegang()
	local reg = RS:FindFirstChild("RemoteRegistry")
	if not reg then
		return nil
	end
	local ok, mod = pcall(require, reg)
	if not ok or type(mod) ~= "table" then
		return nil
	end
	local getter = mod.get or mod.cari
	if getter then
		local ok2, res = pcall(getter, "TasPegang")
		if ok2 and typeof(res) == "Instance" then
			return res
		end
		if getupvalues then
			local ok3, ups = pcall(getupvalues, getter)
			if ok3 and ups then
				for _, up in ipairs(ups) do
					if type(up) == "table" and typeof(up.TasPegang) == "Instance" then
						return up.TasPegang
					end
				end
			end
		end
	end
	if typeof(mod.TasPegang) == "Instance" then
		return mod.TasPegang
	end
	return nil
end

local remote = resolveTasPegang()
print("[probe] TasPegang:", remote and remote:GetFullName() or "TIDAK KETEMU")
if not remote then
	return
end

local function charTools()
	local t = {}
	local char = plr.Character
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") then
				t[ch.Name] = ch
			end
		end
	end
	return t
end

print("[probe] === Tes pegang Jagung varian argumen ===")
for _, arg in ipairs({ "bahan:Jagung", "hasil:Jagung", "Jagung", "item:Jagung", "panen:Jagung" }) do
	local before = charTools()
	local ok, res = pcall(function()
		return remote:InvokeServer("pegang", arg)
	end)
	print("[probe] Invoke pegang,", arg, "->", ok and tostring(res) or ("ERROR " .. tostring(res)))
	task.wait(0.9)
	local after = charTools()
	local found = false
	for name, tool in pairs(after) do
		if not before[name] then
			found = true
			local attrs = {}
			for k, v in pairs(tool:GetAttributes()) do
				attrs[#attrs + 1] = k .. "=" .. tostring(v)
			end
			print("[probe] Tool BARU di karakter:", name, "| Attr:", table.concat(attrs, " "))
		end
	end
	if found then
		print("[probe] FORMAT PEGANG BAHAN KETEMU:", arg)
		break
	else
		print("[probe] arg", arg, "belum kepegang")
	end
end
print("[probe] selesai.")
