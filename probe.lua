-- probe.lua v6 -- klik slot bibit pakai input mouse asli (VirtualInputManager).
local plr = game:GetService("Players").LocalPlayer
local VIM = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")

local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
if not bp then
	print("[probe] BackpackGui tidak ketemu")
	return
end

local function findByName(root, name)
	for _, d in ipairs(root:GetDescendants()) do
		if d.Name == name then
			return d
		end
	end
	return nil
end

local function judulText()
	local aksi = findByName(bp, "Aksi")
	local j = aksi and aksi:FindFirstChild("Judul")
	return j and j.Text or "?"
end

local function checkTool(label)
	task.wait(1)
	local char = plr.Character
	local any = false
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") then
				any = true
				print("[probe]", label, "Tool di karakter:", ch.Name, "IsSeed:", tostring(ch:GetAttribute("IsSeed")), "PlantType:", tostring(ch:GetAttribute("PlantType")))
			end
		end
	end
	if not any then
		print("[probe]", label, "Tidak ada Tool di karakter | Judul Aksi:", judulText())
	end
	return any
end

local function vimClick(btn, label)
	local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
	print("[probe] VIM klik", label, "di", tostring(pos), "Visible:", tostring(btn.Visible), "inset:", tostring(GuiService:GetGuiInset()))
	VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
	task.wait(0.12)
	VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
end

local daftar = findByName(bp, "Daftar")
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
print("[probe] Slot Jeruk:", slotBtn and slotBtn:GetFullName() or "TIDAK KETEMU", "| Judul sebelum:", judulText())
if not slotBtn then
	return
end

vimClick(slotBtn, "slot Jeruk")
task.wait(0.7)
print("[probe] Judul sesudah VIM klik slot:", judulText())
if checkTool("sesudah klik slot:") then
	print("[probe] BERHASIL pegang via klik slot")
	print("[probe] selesai.")
	return
end

-- dump tombol di panel Aksi, klik yang mirip Pegang/Pakai
local aksi = findByName(bp, "Aksi")
local aksiBtn = nil
if aksi then
	for _, d in ipairs(aksi:GetDescendants()) do
		if d:IsA("TextButton") or d:IsA("ImageButton") then
			local t = d:IsA("TextButton") and d.Text or ""
			print("[probe] Tombol Aksi:", d.ClassName, d.Name, "| Text=", t, "| Visible=", tostring(d.Visible))
			local tl = (t .. " " .. d.Name):lower()
			if not aksiBtn and (tl:find("pegang", 1, true) or tl:find("pakai", 1, true) or tl:find("gunakan", 1, true)) then
				aksiBtn = d
			end
		end
	end
end
if aksiBtn then
	vimClick(aksiBtn, "tombol aksi")
	checkTool("sesudah klik tombol aksi:")
else
	print("[probe] Tidak ada tombol Pegang/Pakai di panel Aksi")
end
print("[probe] selesai.")
