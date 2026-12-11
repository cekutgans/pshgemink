-- probe.lua v17 -- nama remote registry + GUI toko. Tanpa invoke beli/mouse.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")

print("[probe] === RemoteRegistry ===")
local reg = RS:FindFirstChild("RemoteRegistry")
if reg then
	local ok, mod = pcall(require, reg)
	if ok and type(mod) == "table" then
		local names = {}
		for k, v in pairs(mod) do
			if typeof(v) == "Instance" then
				names[#names + 1] = tostring(k) .. " (" .. v.ClassName .. ")"
			end
		end
		local getter = mod.get or mod.cari
		if getter and getupvalues then
			local ok2, ups = pcall(getupvalues, getter)
			if ok2 and ups then
				for _, up in ipairs(ups) do
					if type(up) == "table" then
						for k, v in pairs(up) do
							if typeof(v) == "Instance" then
								names[#names + 1] = tostring(k) .. " (" .. v.ClassName .. ")"
							end
						end
					end
				end
			end
		end
		table.sort(names)
		for _, n in ipairs(names) do
			print("[probe] remote:", n)
		end
		print("[probe] total remote:", #names)
	else
		print("[probe] require registry gagal:", tostring(mod))
	end
else
	print("[probe] RemoteRegistry tidak ada")
end

print("[probe] === GUI di PlayerGui ===")
if gui then
	for _, ch in ipairs(gui:GetChildren()) do
		print("[probe] gui:", ch.ClassName, ch.Name, ch:IsA("ScreenGui") and ("Enabled=" .. tostring(ch.Enabled)) or "")
	end
end

print("[probe] === Teks berbau toko/beli ===")
local n = 0
if gui then
	for _, d in ipairs(gui:GetDescendants()) do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text and d.Text ~= "" then
			local tl = d.Text:lower()
			if tl:find("beli", 1, true) or tl:find("toko", 1, true) or tl:find("shop", 1, true) or tl:find("harga", 1, true) then
				n = n + 1
				if n <= 40 then
					print("[probe] teks:", d:GetFullName(), "|", d.Text)
				end
			end
		end
	end
end
print("[probe] total teks toko:", n)
print("[probe] selesai.")
