-- probe.lua v44 -- cari modul config olah/tempa di ReplicatedStorage. Read-only, pendek.
local RS = game:GetService("ReplicatedStorage")

for _, d in ipairs(RS:GetDescendants()) do
	if d:IsA("ModuleScript") then
		local n = d.Name:lower()
		if n:find("olah", 1, true) or n:find("tempa", 1, true) or n:find("resep", 1, true)
			or n:find("craft", 1, true) or n:find("papan", 1, true) then
			print("[probe] modul:", d:GetFullName())
			local ok, mod = pcall(require, d)
			if ok and type(mod) == "table" then
				for k, v in pairs(mod) do
					print("[probe]   ", tostring(k), "=", type(v) == "table" and "{...}" or tostring(v))
				end
			else
				print("[probe]    require gagal / bukan tabel:", tostring(mod))
			end
		end
	end
end

local gc = RS:FindFirstChild("GameConfig")
if gc then
	local ok, cfg = pcall(require, gc)
	if ok and type(cfg) == "table" then
		for k, v in pairs(cfg) do
			local n = tostring(k):lower()
			if n:find("olah", 1, true) or n:find("tempa", 1, true) or n:find("resep", 1, true) then
				print("[probe] GameConfig kunci:", tostring(k), "=", type(v))
				if type(v) == "table" then
					for k2, v2 in pairs(v) do
						print("[probe]   ", tostring(k2), "=", type(v2) == "table" and "{...}" or tostring(v2))
					end
				end
			end
		end
	end
end
print("[probe] selesai.")
