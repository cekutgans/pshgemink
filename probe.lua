-- probe.lua v18 -- bongkar GUI toko + handler tombol beli + config bibit. Tanpa invoke beli.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")

print("[probe] === GUI yang mengandung Shop/Toko ===")
local shopGuis = {}
if gui then
	for _, ch in ipairs(gui:GetChildren()) do
		local n = ch.Name:lower()
		if n:find("shop", 1, true) or n:find("toko", 1, true) or n:find("beli", 1, true) then
			shopGuis[#shopGuis + 1] = ch
			print("[probe] shop gui:", ch.ClassName, ch.Name, ch:IsA("ScreenGui") and ("Enabled=" .. tostring(ch.Enabled)) or "")
		end
	end
end
print("[probe] total shop gui:", #shopGuis)

local function dumpHandlers(btn)
	if not getconnections then
		return
	end
	for _, ev in ipairs({ "MouseButton1Click", "Activated" }) do
		local ok, cons = pcall(getconnections, btn[ev])
		if ok and cons then
			for _, con in ipairs(cons) do
				if con.Function then
					local okc, consts = pcall(debug.getconstants, con.Function)
					if okc and consts then
						local parts = {}
						for _, c in ipairs(consts) do
							parts[#parts + 1] = tostring(c)
						end
						print("[probe]   handler", ev, "constants:", table.concat(parts, " | "))
					end
					local oku, ups = pcall(debug.getupvalues, con.Function)
					if oku and ups then
						for i, up in ipairs(ups) do
							print("[probe]   handler", ev, "upvalue", i, typeof(up), tostring(up))
						end
					end
				end
			end
		end
	end
end

local shown = 0
for _, sg in ipairs(shopGuis) do
	print("[probe] === Isi", sg.Name, "===")
	for _, d in ipairs(sg:GetDescendants()) do
		if d:IsA("TextButton") or d:IsA("ImageButton") then
			local txt = d:IsA("TextButton") and d.Text or ""
			print("[probe] tombol:", d:GetFullName(), "| teks:", txt, "| Visible:", tostring(d.Visible))
			shown = shown + 1
			if shown <= 12 then
				dumpHandlers(d)
			end
		elseif d:IsA("TextLabel") and d.Text ~= "" then
			print("[probe] label:", d:GetFullName(), "|", d.Text)
		end
	end
end

print("[probe] === Config: cari tabel shop/bibit ===")
local function scanConfig(modName)
	local m = RS:FindFirstChild(modName)
	if not m then
		print("[probe] config tidak ada:", modName)
		return
	end
	local ok, cfg = pcall(require, m)
	if not ok or type(cfg) ~= "table" then
		print("[probe] require gagal:", modName, tostring(cfg))
		return
	end
	for k, v in pairs(cfg) do
		print("[probe] config", modName, "key:", tostring(k), type(v))
	end
	if type(cfg.Items) == "table" then
		local n = 0
		for id, item in pairs(cfg.Items) do
			if type(item) == "table" then
				local s = tostring(id):lower()
				local disp = tostring(item.display or ""):lower()
				if s:find("bibit", 1, true) or disp:find("bibit", 1, true) or item.IsSeed or item.isSeed or item.seed then
					n = n + 1
					if n <= 30 then
						local parts = {}
						for kk, vv in pairs(item) do
							parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv)
						end
						print("[probe] item bibit:", tostring(id), "|", table.concat(parts, ", "))
					end
				end
			end
		end
		print("[probe] total item bibit di Items:", n)
	end
end
scanConfig("GameConfig")
print("[probe] selesai.")
