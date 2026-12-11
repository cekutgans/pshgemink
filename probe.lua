-- probe.lua v4 -- struktur slot tas + tes klik slot bibit via firesignal.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")

local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
local daftar = nil
if bp then
	for _, d in ipairs(bp:GetDescendants()) do
		if d.Name == "Daftar" then
			daftar = d
			break
		end
	end
end
print("[probe] Daftar:", daftar and daftar:GetFullName() or "TIDAK KETEMU (buka tas kategori Bibit dulu)")
if not daftar then
	return
end

local function dump(inst, depth, budget)
	if budget.n <= 0 then
		return
	end
	budget.n = budget.n - 1
	local extra = ""
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		extra = " | Text=" .. tostring(inst.Text)
	end
	local attrs = {}
	for k, v in pairs(inst:GetAttributes()) do
		attrs[#attrs + 1] = k .. "=" .. tostring(v)
	end
	if #attrs > 0 then
		extra = extra .. " | Attr: " .. table.concat(attrs, " ")
	end
	print("[probe] " .. string.rep("  ", depth) .. inst.ClassName .. " " .. inst.Name .. extra)
	if depth < 3 then
		for _, ch in ipairs(inst:GetChildren()) do
			dump(ch, depth + 1, budget)
		end
	end
end
dump(daftar, 0, { n = 80 })

-- cari slot Bibit Jeruk, klik tombolnya via firesignal
local targetBtn = nil
for _, d in ipairs(daftar:GetDescendants()) do
	if d.Name == "ToolName" and (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:find("Bibit Jeruk", 1, true) then
		local slot = d.Parent
		print("[probe] Slot Jeruk:", slot and (slot.ClassName .. " " .. slot:GetFullName()) or "?")
		if slot then
			if slot:IsA("TextButton") or slot:IsA("ImageButton") then
				targetBtn = slot
			else
				for _, s in ipairs(slot:GetDescendants()) do
					if s:IsA("TextButton") or s:IsA("ImageButton") then
						targetBtn = s
						break
					end
				end
				if not targetBtn and slot.Parent and (slot.Parent:IsA("TextButton") or slot.Parent:IsA("ImageButton")) then
					targetBtn = slot.Parent
				end
			end
		end
		break
	end
end
print("[probe] Tombol slot Jeruk:", targetBtn and (targetBtn.ClassName .. " " .. targetBtn:GetFullName()) or "TIDAK KETEMU")
if targetBtn then
	local clicked = false
	if firesignal then
		local ok, err = pcall(function()
			firesignal(targetBtn.MouseButton1Click)
		end)
		print("[probe] firesignal MouseButton1Click:", ok and "terkirim" or ("ERROR " .. tostring(err)))
		clicked = ok
	end
	if not clicked and getconnections then
		local ok, err = pcall(function()
			for _, c in ipairs(getconnections(targetBtn.MouseButton1Click)) do
				c:Fire()
			end
		end)
		print("[probe] getconnections Fire:", ok and "terkirim" or ("ERROR " .. tostring(err)))
	end
	task.wait(1)
	local char = plr.Character
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") then
				print("[probe] Tool di karakter:", ch.Name, "IsSeed:", tostring(ch:GetAttribute("IsSeed")), "PlantType:", tostring(ch:GetAttribute("PlantType")))
			end
		end
	end
end
print("[probe] selesai.")
