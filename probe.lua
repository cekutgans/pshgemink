-- probe.lua v15 -- dump isi tas + semua teks Jagung di PlayerGui. Tanpa invoke/mouse.
local plr = game:GetService("Players").LocalPlayer
local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")

print("[probe] === ToolName di tas ===")
local n = 0
if bp then
	for _, d in ipairs(bp:GetDescendants()) do
		if d.Name == "ToolName" and (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
			n = n + 1
			if n <= 40 then
				print("[probe] item:", d.Text, "|", d:GetFullName())
			end
		end
	end
end
print("[probe] total ToolName:", n)

print("[probe] === Semua teks mengandung Jagung ===")
local m = 0
if gui then
	for _, d in ipairs(gui:GetDescendants()) do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text and d.Text:lower():find("jagung", 1, true) then
			m = m + 1
			if m <= 40 then
				print("[probe] jagung:", d.ClassName, d.Name, "| Text=", d.Text, "|", d:GetFullName())
			end
		end
	end
end
print("[probe] total teks jagung:", m)
print("[probe] selesai.")
