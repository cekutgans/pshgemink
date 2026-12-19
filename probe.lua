-- probe.lua v31 -- posisi betina vs anak kandang ayam. Read-only, pendek.
local function posOf(inst)
	if not inst then
		return nil
	end
	if inst:IsA("Model") then
		return inst:GetPivot().Position
	elseif inst:IsA("BasePart") then
		return inst.Position
	end
	return nil
end
local function fmt(p)
	return p and string.format("(%.0f,%.0f,%.0f)", p.X, p.Y, p.Z) or "?"
end

for _, d in ipairs(workspace:GetChildren()) do
	if d.Name:find("KandangAyam", 1, true) then
		print("[probe] kandang:", d.Name)
		for _, ch in ipairs(d:GetChildren()) do
			print("[probe]  anak:", ch.ClassName, ch.Name, fmt(posOf(ch)))
		end
	end
end
print("[probe] selesai.")
