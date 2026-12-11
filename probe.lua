-- probe.lua v8 -- struktur hotbar + panel Aksi sesudah slot dipilih.
local plr = game:GetService("Players").LocalPlayer
local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
if not bp then
	print("[probe] BackpackGui tidak ketemu")
	return
end

local function dumpChildren(inst, label, depth)
	print("[probe] === " .. label .. " ===")
	if not inst then
		print("[probe] (tidak ada)")
		return
	end
	local n = 0
	local function rec(node, d)
		n = n + 1
		if n > 70 then
			return
		end
		local extra = ""
		if node:IsA("TextLabel") or node:IsA("TextButton") then
			extra = " | Text=" .. tostring(node.Text)
		end
		if node:IsA("GuiObject") then
			extra = extra .. " | Visible=" .. tostring(node.Visible)
		end
		local attrs = {}
		for k, v in pairs(node:GetAttributes()) do
			attrs[#attrs + 1] = k .. "=" .. tostring(v)
		end
		if #attrs > 0 then
			extra = extra .. " | Attr: " .. table.concat(attrs, " ")
		end
		print("[probe] " .. string.rep("  ", d) .. node.ClassName .. " " .. node.Name .. extra)
		if d < depth then
			for _, ch in ipairs(node:GetChildren()) do
				rec(ch, d + 1)
			end
		end
	end
	rec(inst, 0)
end

local function findByName(root, name)
	for _, d in ipairs(root:GetDescendants()) do
		if d.Name == name then
			return d
		end
	end
	return nil
end

dumpChildren(bp, "BackpackGui (2 level)", 2)

print("[probe] === Elemen berbau Hotbar ===")
local hn = 0
for _, d in ipairs(bp:GetDescendants()) do
	if d.Name:lower():find("hotbar", 1, true) then
		hn = hn + 1
		if hn <= 40 then
			local extra = ""
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				extra = " | Text=" .. tostring(d.Text)
			end
			print("[probe] H:", d.ClassName, d:GetFullName(), extra)
		end
	end
end
print("[probe] total elemen hotbar:", hn)

-- pilih slot Jeruk via handler, lalu dump panel Aksi
local daftar = findByName(bp, "Daftar")
local slotBtn = nil
if daftar then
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
end
print("[probe] Slot Jeruk:", slotBtn and slotBtn:GetFullName() or "TIDAK KETEMU")
if slotBtn and getconnections then
	for _, evName in ipairs({ "MouseButton1Click", "Activated" }) do
		local ok, cons = pcall(function()
			return getconnections(slotBtn[evName])
		end)
		if ok and cons then
			for _, c in ipairs(cons) do
				if c.Function then
					pcall(c.Function)
				end
			end
			print("[probe] handler", evName, "dipanggil:", #cons)
		end
	end
	task.wait(0.7)
end
local aksi = findByName(bp, "Aksi")
dumpChildren(aksi, "Panel Aksi sesudah pilih slot", 3)
print("[probe] selesai.")
