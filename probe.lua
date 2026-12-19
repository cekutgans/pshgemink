-- probe.lua v27 -- daftar prompt tetas/panen ayam. Read-only, output pendek.
local shown = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local t = (d.ActionText .. " " .. d.ObjectText):lower()
		if t:find("tetas", 1, true) or t:find("telur", 1, true) or t:find("ayam", 1, true) or t:find("panen", 1, true) or t:find("ambil", 1, true) then
			shown = shown + 1
			if shown <= 20 then
				print("[probe] prompt:", d.ActionText, "/", d.ObjectText, "| di:", d.Parent and d.Parent:GetFullName() or "?")
			end
		end
	end
end
print("[probe] total prompt cocok:", shown)
print("[probe] selesai.")
