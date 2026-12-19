-- probe.lua v30 -- atribut ayam betina dewasa + posisi vs penetasan. Read-only, pendek.
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") and d.ActionText:lower():find("ambil ayam") then
		local betina = d.Parent and d.Parent.Parent
		local kandang = d.Parent
		while kandang and not kandang.Name:find("KandangAyam", 1, true) do
			kandang = kandang.Parent
		end
		local attrs = {}
		if betina then
			for k, v in pairs(betina:GetAttributes()) do
				attrs[#attrs + 1] = k .. "=" .. tostring(v)
			end
		end
		local jarak = "?"
		if kandang and betina then
			local pen = kandang:FindFirstChild("Penetasan", true)
			local bp = betina:IsA("Model") and betina:GetPivot().Position
			local pp = pen and pen:IsA("Model") and pen:GetPivot().Position or (pen and pen:IsA("BasePart") and pen.Position)
			if bp and pp then
				jarak = string.format("%.1f", (bp - pp).Magnitude)
			end
		end
		print("[probe] betina:", betina and betina:GetFullName() or "?", "| attr:", table.concat(attrs, ", "), "| jarak ke penetasan:", jarak)
	end
end
print("[probe] selesai.")
