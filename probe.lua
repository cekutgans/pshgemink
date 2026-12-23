-- probe.lua v34 -- daftar semua ayam di kandang buat pilah panen. Read-only, pendek.
for _, d in ipairs(workspace:GetChildren()) do
	if d.Name:find("KandangAyam", 1, true) then
		local info = d:FindFirstChild("Info")
		local lvl = "?"
		if info then
			for _, desc in ipairs(info:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Text:find("Lv") then
					lvl = desc.Text
				end
			end
		end
		print("[probe] kandang:", d.Name, "|", lvl)
		for _, ch in ipairs(d:GetChildren()) do
			local prompt = ch:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt or ch.Name:lower():find("ayam") or ch.Name:lower():find("betina") or ch.Name:lower():find("jantan") or ch.Name:lower():find("anak") then
				local attrs = {}
				for k, v in pairs(ch:GetAttributes()) do
					if k ~= "RBX_ReimportId" then
						attrs[#attrs + 1] = k .. "=" .. tostring(v)
					end
				end
				print("[probe]  ", ch.ClassName, ch.Name,
					"| prompt:", prompt and (prompt.ActionText .. " / " .. prompt.ObjectText .. " enabled=" .. tostring(prompt.Enabled)) or "-",
					"| attr:", table.concat(attrs, ", "))
			end
		end
	end
end
print("[probe] selesai.")
