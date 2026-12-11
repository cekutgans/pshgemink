-- probe.lua v22 -- scan semua tombol cari ShopBuy + isi Plants. Output pendek.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")

local seen = {}
local hits = 0
local function scanFn(fn, label, depth)
	if seen[fn] or depth > 3 then
		return
	end
	seen[fn] = true
	local okc, consts = pcall(debug.getconstants, fn)
	if okc and consts then
		for _, c in ipairs(consts) do
			if tostring(c):find("ShopBuy", 1, true) then
				hits = hits + 1
				local parts = {}
				for _, cc in ipairs(consts) do
					parts[#parts + 1] = tostring(cc)
				end
				print("[probe] KETEMU ShopBuy di", label)
				print("[probe] constants:", table.concat(parts, " | "))
				local oku, ups = pcall(debug.getupvalues, fn)
				if oku and ups then
					for i, up in ipairs(ups) do
						print("[probe] upvalue", i, typeof(up), tostring(up))
					end
				end
				break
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
		if d:IsA("TextButton") or d:IsA("ImageButton") then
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
print("[probe] total ketemu ShopBuy:", hits)

local pc = RS:FindFirstChild("PlantCatalog")
if pc then
	local ok, cat = pcall(require, pc)
	if ok and type(cat) == "table" then
		if type(cat.Plants) == "table" then
			local names = {}
			local sample = nil
			for k, v in pairs(cat.Plants) do
				names[#names + 1] = tostring(k)
				if not sample and type(v) == "table" then
					sample = { k, v }
				end
			end
			table.sort(names)
			print("[probe] Plants:", table.concat(names, ", "))
			if sample then
				local parts = {}
				for kk, vv in pairs(sample[2]) do
					parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv)
				end
				print("[probe] contoh Plants." .. tostring(sample[1]) .. ":", table.concat(parts, ", "))
			end
		end
		print("[probe] NamaBibit:", type(cat.NamaBibit), tostring(cat.NamaBibit))
		print("[probe] KataBibit:", type(cat.KataBibit), tostring(cat.KataBibit))
	end
end
print("[probe] selesai.")
