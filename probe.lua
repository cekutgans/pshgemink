-- probe.lua v40 -- dump GUI yang lagi kebuka: nama ScreenGui + teks papan/asah/olah. Read-only.
local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")

for _, sg in ipairs(gui:GetChildren()) do
	if sg:IsA("ScreenGui") then
		print("[probe] ScreenGui:", sg.Name, "| enabled:", tostring(sg.Enabled))
	end
end

local shown = 0
for _, d in ipairs(gui:GetDescendants()) do
	if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Text ~= "" then
		local t = d.Text:lower()
		if t:find("papan", 1, true) or t:find("asah", 1, true) or t:find("olah", 1, true)
			or t:find("kayu", 1, true) or t:find("batu", 1, true) then
			shown = shown + 1
			if shown <= 30 then
				print("[probe] teks:", d.Text, "| di:", d:GetFullName())
			end
		end
	end
end
print("[probe] total teks cocok:", shown)
print("[probe] selesai.")
