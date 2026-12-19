-- probe.lua v28 -- semua prompt di dalam KandangAyam, teks apa pun. Read-only.
local shown = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local path = d:GetFullName()
		if path:find("KandangAyam", 1, true) then
			shown = shown + 1
			if shown <= 25 then
				print("[probe] prompt:", d.ActionText, "/", d.ObjectText, "| enabled:", tostring(d.Enabled), "| di:", path)
			end
		end
	end
end
print("[probe] total prompt kandang ayam:", shown)
print("[probe] selesai.")
