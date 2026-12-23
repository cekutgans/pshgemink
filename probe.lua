-- probe.lua v33 -- kapasitas kandang ayam: isi Info/Papan + hitung ayam. Read-only, pendek.
for _, d in ipairs(workspace:GetChildren()) do
	if d.Name:find("KandangAyam", 1, true) then
		print("[probe] kandang:", d.Name)
		local counts = {}
		for _, ch in ipairs(d:GetChildren()) do
			counts[ch.Name] = (counts[ch.Name] or 0) + 1
		end
		local parts = {}
		for k, v in pairs(counts) do
			parts[#parts + 1] = k .. " x" .. v
		end
		table.sort(parts)
		print("[probe] isi:", table.concat(parts, ", "))
		for _, name in ipairs({ "Info", "Papan" }) do
			local part = d:FindFirstChild(name)
			if part then
				local attrs = {}
				for k, v in pairs(part:GetAttributes()) do
					attrs[#attrs + 1] = k .. "=" .. tostring(v)
				end
				print("[probe]", name, "attr:", table.concat(attrs, ", "))
				for _, desc in ipairs(part:GetDescendants()) do
					if desc:IsA("TextLabel") and desc.Text ~= "" then
						print("[probe]", name, "teks:", desc.Text)
					end
				end
			end
		end
		local attrs = {}
		for k, v in pairs(d:GetAttributes()) do
			attrs[#attrs + 1] = k .. "=" .. tostring(v)
		end
		print("[probe] kandang attr:", table.concat(attrs, ", "))
	end
end
print("[probe] selesai.")
