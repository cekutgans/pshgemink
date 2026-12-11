-- probe.lua v9 -- semua slot Bibit Jeruk di GUI + panggil handler urut Down/Up/Click.
local plr = game:GetService("Players").LocalPlayer
local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
if not bp then
	print("[probe] BackpackGui tidak ketemu")
	return
end

local function visChain(inst)
	local parts = {}
	local p = inst
	while p and p ~= gui do
		if p:IsA("GuiObject") then
			parts[#parts + 1] = p.Name .. "=" .. tostring(p.Visible)
		end
		p = p.Parent
	end
	return table.concat(parts, " < ")
end

local function checkTool(label)
	task.wait(0.8)
	local char = plr.Character
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") and ch:GetAttribute("IsSeed") then
				print("[probe]", label, "BERHASIL tool bibit di karakter:", ch.Name)
				return true
			end
		end
	end
	print("[probe]", label, "belum kepegang")
	return false
end

print("[probe] === Semua ToolName Bibit Jeruk ===")
local slots = {}
for _, d in ipairs(bp:GetDescendants()) do
	if d.Name == "ToolName" and (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:find("Bibit Jeruk", 1, true) then
		local btn = nil
		local p = d.Parent
		while p and p ~= bp do
			if p:IsA("TextButton") or p:IsA("ImageButton") then
				btn = p
				break
			end
			p = p.Parent
		end
		print("[probe] ToolName:", d:GetFullName(), "| Text=", d.Text)
		print("[probe]  tombol:", btn and btn:GetFullName() or "tidak ada")
		if btn then
			print("[probe]  Visible chain:", visChain(btn))
			print("[probe]  AbsPos:", tostring(btn.AbsolutePosition), "AbsSize:", tostring(btn.AbsoluteSize))
			slots[#slots + 1] = btn
		end
	end
end
print("[probe] total slot Jeruk:", #slots)

for idx, btn in ipairs(slots) do
	print("[probe] === Coba slot", idx, btn:GetFullName(), "===")
	if getconnections then
		for _, evName in ipairs({ "MouseButton1Down", "MouseButton1Up", "MouseButton1Click", "Activated" }) do
			local ok, cons = pcall(function()
				return getconnections(btn[evName])
			end)
			if ok and cons and #cons > 0 then
				for _, c in ipairs(cons) do
					if c.Function then
						pcall(c.Function)
					end
				end
				print("[probe] handler", evName, "dipanggil:", #cons)
				task.wait(0.3)
			end
		end
	end
	if checkTool("slot " .. idx .. ":") then
		break
	end
end
print("[probe] selesai.")
