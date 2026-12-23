-- probe.lua v35 -- semua prompt kandang ayam + jenis ayamnya. Read-only, pendek.
for _, d in ipairs(workspace:GetChildren()) do
	if d.Name:find("KandangAyam", 1, true) then
		print("[probe] kandang:", d.Name)
		for _, desc in ipairs(d:GetDescendants()) do
			if desc:IsA("ProximityPrompt") then
				print("[probe]  prompt:", desc.ActionText, "/", desc.ObjectText, "| enabled:", tostring(desc.Enabled), "| di:", desc:GetFullName())
			end
		end
	end
end
print("[probe] selesai.")
