-- probe.lua v16 -- dump semua teks tas saat kategori Bahan dibuka.
local plr = game:GetService("Players").LocalPlayer
local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
if not bp then
	print("[probe] BackpackGui tidak ketemu")
	return
end

local function rel(inst)
	local p = inst:GetFullName()
	local prefix = "Players." .. plr.Name .. ".PlayerGui."
	if p:sub(1, #prefix) == prefix then
		return p:sub(#prefix + 1)
	end
	return p
end

print("[probe] === Semua teks di BackpackGui ===")
local n = 0
for _, d in ipairs(bp:GetDescendants()) do
	if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text and d.Text ~= "" then
		local r = rel(d)
		if not r:find(".Rail.", 1, true) and not r:find("BilahKategori", 1, true) then
			n = n + 1
			if n <= 80 then
				print("[probe] T:", r, "|", d.Text)
			end
		end
	end
end
print("[probe] total teks:", n)
print("[probe] selesai.")
