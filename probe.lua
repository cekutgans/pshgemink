-- probe.lua v19 -- versi pendek: handler ShopBuy + id bibit saja. Tanpa invoke beli.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")

print("[probe] === Tombol dengan handler ShopBuy/beli ===")
local found = 0
if gui and getconnections then
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextButton") or d:IsA("ImageButton") then
			for _, ev in ipairs({ "MouseButton1Click", "Activated" }) do
				local ok, cons = pcall(getconnections, d[ev])
				if ok and cons then
					for _, con in ipairs(cons) do
						if con.Function then
							local okc, consts = pcall(debug.getconstants, con.Function)
							if okc and consts then
								local hit = false
								for _, c in ipairs(consts) do
									local s = tostring(c)
									if s:find("ShopBuy", 1, true) or s:lower():find("beli", 1, true) then
										hit = true
										break
									end
								end
								if hit then
									found = found + 1
									if found <= 8 then
										local parts = {}
										for _, c in ipairs(consts) do
											parts[#parts + 1] = tostring(c)
										end
										print("[probe] tombol:", d.Name, "| teks:", d:IsA("TextButton") and d.Text or "-")
										print("[probe] constants:", table.concat(parts, " | "))
										local oku, ups = pcall(debug.getupvalues, con.Function)
										if oku and ups then
											for i, up in ipairs(ups) do
												print("[probe] upvalue", i, typeof(up), tostring(up))
											end
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end
end
print("[probe] total handler ShopBuy/beli:", found)

print("[probe] === Id bibit di config ===")
local m = RS:FindFirstChild("GameConfig")
local ok, cfg = pcall(require, m)
if ok and type(cfg) == "table" and type(cfg.Items) == "table" then
	local n = 0
	for id, item in pairs(cfg.Items) do
		if type(item) == "table" then
			local s = tostring(id):lower()
			local disp = tostring(item.display or ""):lower()
			if s:find("bibit", 1, true) or disp:find("bibit", 1, true) then
				n = n + 1
				if n <= 20 then
					print("[probe] bibit:", tostring(id), "| display:", tostring(item.display), "| harga:", tostring(item.harga))
				end
			end
		end
	end
	print("[probe] total bibit:", n)
else
	print("[probe] config Items tidak kebaca")
end
print("[probe] selesai.")
