-- probe.lua v10 -- klik slot bibit pakai input asli berbagai cara.
local plr = game:GetService("Players").LocalPlayer
local VIM = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
if not bp then
	print("[probe] BackpackGui tidak ketemu")
	return
end

local slotBtn = nil
for _, d in ipairs(bp:GetDescendants()) do
	if d.Name == "ToolName" and (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:find("Bibit Jeruk", 1, true) then
		local p = d.Parent
		while p and p ~= bp do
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
local center = slotBtn.AbsolutePosition + slotBtn.AbsoluteSize / 2
local inset = GuiService:GetGuiInset()
print("[probe] AbsPos:", tostring(slotBtn.AbsolutePosition), "AbsSize:", tostring(slotBtn.AbsoluteSize))
print("[probe] Center:", tostring(center), "Inset:", tostring(inset), "Visible:", tostring(slotBtn.Visible))
print("[probe] Mouse sekarang:", tostring(UIS:GetMouseLocation()))

local function checkTool(label)
	task.wait(0.9)
	local char = plr.Character
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") and ch:GetAttribute("IsSeed") then
				print("[probe]", label, "BERHASIL kepegang:", ch.Name)
				return true
			end
		end
	end
	print("[probe]", label, "belum kepegang")
	return false
end

-- Cara 1: mousemoveabs + mouse1click (fungsi executor)
if mousemoveabs and mouse1click then
	print("[probe] Cara 1: mousemoveabs + mouse1click di", tostring(center))
	mousemoveabs(center.X, center.Y)
	task.wait(0.25)
	print("[probe] Mouse sesudah move:", tostring(UIS:GetMouseLocation()))
	mouse1click()
	if checkTool("Cara 1:") then
		print("[probe] selesai.")
		return
	end
else
	print("[probe] Cara 1: mousemoveabs/mouse1click tidak tersedia")
end

-- Cara 2: VIM klik di center
print("[probe] Cara 2: VIM klik center")
VIM:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 0)
task.wait(0.15)
VIM:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 0)
if checkTool("Cara 2:") then
	print("[probe] selesai.")
	return
end

-- Cara 3: VIM klik center + inset
local p3 = center + inset
print("[probe] Cara 3: VIM klik center+inset di", tostring(p3))
VIM:SendMouseButtonEvent(p3.X, p3.Y, 0, true, game, 0)
task.wait(0.15)
VIM:SendMouseButtonEvent(p3.X, p3.Y, 0, false, game, 0)
if checkTool("Cara 3:") then
	print("[probe] selesai.")
	return
end

-- Cara 4: VirtualUser ClickButton1
print("[probe] Cara 4: VirtualUser ClickButton1")
local ok, err = pcall(function()
	VirtualUser:ClickButton1(center)
end)
print("[probe] ClickButton1:", ok and "terkirim" or ("ERROR " .. tostring(err)))
if checkTool("Cara 4:") then
	print("[probe] selesai.")
	return
end

-- Cara 5: VIM sentuh (touch)
print("[probe] Cara 5: VIM touch di center")
local ok5, err5 = pcall(function()
	VIM:SendTouchEvent(1, 0, center.X, center.Y)
	task.wait(0.15)
	VIM:SendTouchEvent(1, 2, center.X, center.Y)
end)
print("[probe] SendTouchEvent:", ok5 and "terkirim" or ("ERROR " .. tostring(err5)))
checkTool("Cara 5:")
print("[probe] selesai.")
