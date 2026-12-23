-- probe.lua v36 -- isi kandang pas penuh: nama anak kandang + teks Info. Read-only, pendek.
for _, d in ipairs(workspace:GetChildren()) do
	if d.Name:find("KandangAyam", 1, true) then
		print("[probe] kandang:", d.Name)
		for _, ch in ipairs(d:GetChildren()) do
			print("[probe]  anak:", ch.ClassName, ch.Name)
		end
		local info = d:FindFirstChild("Info")
		if info then
			for _, desc in ipairs(info:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Text ~= "" then
					print("[probe]  Info teks:", desc.Text)
				end
			end
		end
	end
end
print("[probe] selesai.")
