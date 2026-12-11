-- probe.lua v7 -- cari tool bibit di semua tempat + bongkar handler tombol slot.
local plr = game:GetService("Players").LocalPlayer

print("[probe] === Cari Tool IsSeed di mana-mana ===")
local roots = { plr, plr.Character, workspace }
local foundTools = {}
for _, root in ipairs(roots) do
	if root then
		local ok, desc = pcall(function()
			return root:GetDescendants()
		end)
		if ok then
			for _, d in ipairs(desc) do
				if d:IsA("Tool") and d:GetAttribute("IsSeed") then
					foundTools[#foundTools + 1] = d
					print("[probe] Tool bibit:", d:GetFullName(), "PlantType:", tostring(d:GetAttribute("PlantType")), "Count:", tostring(d:GetAttribute("Count")))
				end
			end
		end
	end
end
print("[probe] total tool bibit ketemu:", #foundTools)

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
if not daftar then
	print("[probe] Daftar tidak ada - buka tas kategori Bibit dulu")
	return
end

local slotBtn = nil
for _, d in ipairs(daftar:GetDescendants()) do
	if d.Name == "ToolName" and (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:find("Bibit Jeruk", 1, true) then
		local p = d.Parent
		while p and p ~= daftar do
			if p:IsA("TextButton") or p:IsA("ImageButton") then
				slotBtn = p
				break
			end
			p = p.Parent
		end
		break
	end
end
print("[probe] Slot Jeruk:", slotBtn and slotBtn:GetFullName() or "TIDAK KETEMU")
if not slotBtn then
	return
end

print("[probe] === Bongkar handler tombol slot ===")
local handlers = {}
if getconnections then
	for _, evName in ipairs({ "MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up" }) do
		local ok, cons = pcall(function()
			return getconnections(slotBtn[evName])
		end)
		if ok and cons then
			print("[probe] Event", evName, "handler:", #cons)
			for i, c in ipairs(cons) do
				local fn = c.Function
				print("[probe]  handler", i, "Function:", tostring(fn))
				if fn then
					handlers[#handlers + 1] = fn
					if getupvalues then
						local ok2, ups = pcall(getupvalues, fn)
						if ok2 and ups then
							for k, v in pairs(ups) do
								if typeof(v) == "Instance" or typeof(v) == "string" then
									print("[probe]   upvalue", tostring(k), "=", typeof(v) == "Instance" and (v.ClassName .. " " .. v:GetFullName()) or ('"' .. v .. '"'))
								end
							end
						end
					end
					if getconstants then
						local ok3, consts = pcall(getconstants, fn)
						if ok3 and consts then
							for k, v in pairs(consts) do
								if typeof(v) == "string" then
									print("[probe]   constant", tostring(k), "=", '"' .. v .. '"')
								end
							end
						end
					end
				end
			end
		else
			print("[probe] Event", evName, "gagal dibaca")
		end
	end
else
	print("[probe] getconnections tidak tersedia")
end

print("[probe] === Panggil handler langsung ===")
for i, fn in ipairs(handlers) do
	local ok, err = pcall(fn)
	print("[probe] handler", i, ok and "terpanggil" or ("ERROR " .. tostring(err)))
	task.wait(0.5)
end
task.wait(1)
local char = plr.Character
local any = false
if char then
	for _, ch in ipairs(char:GetChildren()) do
		if ch:IsA("Tool") then
			any = true
			print("[probe] Tool di karakter:", ch.Name, "IsSeed:", tostring(ch:GetAttribute("IsSeed")), "PlantType:", tostring(ch:GetAttribute("PlantType")))
		end
	end
end
if not any then
	print("[probe] Tidak ada Tool di karakter")
end
print("[probe] selesai.")
