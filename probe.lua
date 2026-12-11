-- probe.lua v5 -- klik slot bibit lalu tombol aksi (Pegang) di panel Aksi.
local plr = game:GetService("Players").LocalPlayer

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

local function dumpTree(inst, label)
	print("[probe] === " .. label .. " ===")
	if not inst then
		print("[probe] (tidak ada)")
		return
	end
	local n = 0
	local function rec(node, depth)
		n = n + 1
		if n > 60 then
			return
		end
		local extra = ""
		if node:IsA("TextLabel") or node:IsA("TextButton") then
			extra = " | Text=" .. tostring(node.Text)
		end
		if node:IsA("GuiObject") then
			extra = extra .. " | Visible=" .. tostring(node.Visible)
		end
		print("[probe] " .. string.rep("  ", depth) .. node.ClassName .. " " .. node.Name .. extra)
		if depth < 3 then
			for _, ch in ipairs(node:GetChildren()) do
				rec(ch, depth + 1)
			end
		end
	end
	rec(inst, 0)
end

local function clickBtn(btn, label)
	if not btn then
		print("[probe] klik", label, ": tombol tidak ada")
		return
	end
	print("[probe] klik", label, ":", btn.ClassName, btn:GetFullName())
	if firesignal then
		pcall(function()
			firesignal(btn.MouseButton1Click)
		end)
		pcall(function()
			firesignal(btn.Activated)
		end)
		print("[probe] firesignal terkirim")
	elseif getconnections then
		pcall(function()
			for _, c in ipairs(getconnections(btn.MouseButton1Click)) do
				c:Fire()
			end
			for _, c in ipairs(getconnections(btn.Activated)) do
				c:Fire()
			end
		end)
		print("[probe] getconnections terkirim")
	else
		print("[probe] firesignal/getconnections tidak tersedia")
	end
end

local function checkTool()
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
end

local daftar = findByName(bp, "Daftar")
local aksi = findByName(bp, "Aksi")
print("[probe] Daftar:", daftar and "ada" or "TIDAK ADA", "| Aksi:", aksi and "ada" or "TIDAK ADA")
if not daftar then
	print("[probe] Buka tas kategori Bibit dulu")
	return
end

-- cari slot Jeruk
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
dumpTree(aksi, "Panel Aksi SEBELUM klik slot")
clickBtn(slotBtn, "slot Jeruk")
task.wait(0.7)
aksi = findByName(bp, "Aksi")
dumpTree(aksi, "Panel Aksi SESUDAH klik slot")

-- cari tombol Pegang/Pakai di panel Aksi
local aksiBtn = nil
if aksi then
	for _, d in ipairs(aksi:GetDescendants()) do
		if d:IsA("TextButton") or d:IsA("ImageButton") then
			local t = ""
			if d:IsA("TextButton") then
				t = d.Text
			end
			local tl = (t .. " " .. d.Name):lower()
			if tl:find("pegang", 1, true) or tl:find("pakai", 1, true) or tl:find("gunakan", 1, true) or tl:find("tanam", 1, true) then
				aksiBtn = d
				print("[probe] Tombol aksi ketemu:", d.ClassName, d.Name, "| Text=", t)
				break
			end
		end
	end
end
if aksiBtn then
	clickBtn(aksiBtn, "tombol aksi")
else
	print("[probe] Tombol Pegang/Pakai tidak ketemu di panel Aksi")
end
checkTool()
print("[probe] selesai.")
