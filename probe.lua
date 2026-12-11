-- probe.lua v21 -- super pendek: cuma baris yang nyebut ShopBuy + nama tanaman.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")

local seen = {}
local function scanFn(fn, label, depth)
	if seen[fn] or depth > 3 then
		return
	end
	seen[fn] = true
	local okc, consts = pcall(debug.getconstants, fn)
	if okc and consts then
		local hit = false
		for _, c in ipairs(consts) do
			if tostring(c):find("ShopBuy", 1, true) then
				hit = true
				break
			end
		end
		if hit then
			local parts = {}
			for _, c in ipairs(consts) do
				parts[#parts + 1] = tostring(c)
			end
			print("[probe] KETEMU ShopBuy di", label)
			print("[probe] constants:", table.concat(parts, " | "))
			local oku, ups = pcall(debug.getupvalues, fn)
			if oku and ups then
				for i, up in ipairs(ups) do
					print("[probe] upvalue", i, typeof(up), tostring(up))
				end
			end
		end
	end
	local oku, ups = pcall(debug.getupvalues, fn)
	if oku and ups then
		for i, up in ipairs(ups) do
			if type(up) == "function" then
				scanFn(up, label .. ".up" .. i, depth + 1)
			end
		end
	end
end

if gui and getconnections then
	for _, d in ipairs(gui:GetDescendants()) do
		if (d:IsA("TextButton") or d:IsA("ImageButton")) and (d.Name == "TombolUtama" or d.Name == "TombolAksi" or d.Name == "BuyButton") then
			for _, ev in ipairs({ "MouseButton1Click", "Activated" }) do
				local ok, cons = pcall(getconnections, d[ev])
				if ok and cons then
					for _, con in ipairs(cons) do
						if con.Function then
							scanFn(con.Function, d.Name, 1)
						end
					end
				end
			end
		end
	end
end
print("[probe] scan ShopBuy selesai")

local pc = RS:FindFirstChild("PlantCatalog")
if pc then
	local ok, cat = pcall(require, pc)
	if ok and type(cat) == "table" then
		local names = {}
		for k in pairs(cat) do
			names[#names + 1] = tostring(k)
		end
		table.sort(names)
		print("[probe] PlantCatalog:", table.concat(names, ", "))
	else
		print("[probe] PlantCatalog gagal:", tostring(cat))
	end
end
print("[probe] selesai.")
