-- probe.lua v20 -- constants fungsi beli + katalog tanaman. Tanpa invoke beli.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")

local function dumpFn(fn, label, depth)
	local okc, consts = pcall(debug.getconstants, fn)
	if okc and consts then
		local parts = {}
		for _, c in ipairs(consts) do
			parts[#parts + 1] = tostring(c)
		end
		print("[probe]", label, "constants:", table.concat(parts, " | "))
	end
	local oku, ups = pcall(debug.getupvalues, fn)
	if oku and ups then
		for i, up in ipairs(ups) do
			print("[probe]", label, "upvalue", i, typeof(up), tostring(up))
			if type(up) == "function" and depth < 2 then
				dumpFn(up, label .. ".up" .. i, depth + 1)
			elseif type(up) == "table" then
				local n = 0
				for k, v in pairs(up) do
					n = n + 1
					if n <= 10 then
						print("[probe]", label, "up" .. i, "isi:", tostring(k), "=", tostring(v))
					end
				end
			end
		end
	end
end

print("[probe] === Fungsi di balik tombol beli ===")
if gui and getconnections then
	for _, d in ipairs(gui:GetDescendants()) do
		if (d:IsA("TextButton") or d:IsA("ImageButton")) and (d.Name == "TombolUtama" or d.Name == "TombolAksi" or d.Name == "BuyButton") then
			print("[probe] tombol:", d.Name, d:GetFullName())
			for _, ev in ipairs({ "MouseButton1Click", "Activated" }) do
				local ok, cons = pcall(getconnections, d[ev])
				if ok and cons then
					for _, con in ipairs(cons) do
						if con.Function then
							dumpFn(con.Function, d.Name .. "." .. ev, 1)
						end
					end
				end
			end
		end
	end
end

print("[probe] === PlantCatalog ===")
local pc = RS:FindFirstChild("PlantCatalog")
if pc then
	local ok, cat = pcall(require, pc)
	if ok and type(cat) == "table" then
		local n = 0
		for k, v in pairs(cat) do
			n = n + 1
			if n <= 15 then
				if type(v) == "table" then
					local parts = {}
					for kk, vv in pairs(v) do
						parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv)
					end
					print("[probe] tanaman:", tostring(k), "|", table.concat(parts, ", "))
				else
					print("[probe] tanaman:", tostring(k), "=", tostring(v))
				end
			end
		end
		print("[probe] total PlantCatalog:", n)
	else
		print("[probe] require PlantCatalog gagal:", tostring(cat))
	end
else
	print("[probe] PlantCatalog tidak ada")
end

print("[probe] === Contoh id Items ===")
local m = RS:FindFirstChild("GameConfig")
local ok, cfg = pcall(require, m)
if ok and type(cfg) == "table" then
	for k, v in pairs(cfg) do
		print("[probe] GameConfig key:", tostring(k), type(v))
	end
	if type(cfg.Items) == "table" then
		local n = 0
		for id, item in pairs(cfg.Items) do
			n = n + 1
			if n <= 15 then
				print("[probe] item:", tostring(id), "| display:", type(item) == "table" and tostring(item.display) or "-", "| harga:", type(item) == "table" and tostring(item.harga) or "-")
			end
		end
		print("[probe] total Items:", n)
	end
end
print("[probe] selesai.")
