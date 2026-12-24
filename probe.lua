-- probe.lua v39 -- handler tombol GUI olah: cari kunci papan/asah. Read-only, pendek.
local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")

local function consts(fn)
	local out = {}
	if getconstants then
		local ok, cs = pcall(getconstants, fn)
		if ok and cs then
			for _, c in ipairs(cs) do
				if type(c) == "string" and c ~= "" then
					out[#out + 1] = c
				end
			end
		end
	end
	return out
end

local function interesting(s)
	local t = s:lower()
	return t:find("papan", 1, true) or t:find("asah", 1, true) or t:find("olah", 1, true)
		or t:find("kayu", 1, true) or t:find("batu", 1, true) or t:find("potong", 1, true)
		or t:find("giling", 1, true)
end

local shown = 0
for _, d in ipairs(gui:GetDescendants()) do
	if d:IsA("TextButton") or d:IsA("ImageButton") then
		local label = d:IsA("TextButton") and d.Text or ""
		if getconnections then
			local ok, conns = pcall(getconnections, d.MouseButton1Click)
			if ok and conns then
				for _, conn in ipairs(conns) do
					local fn = conn.Function
					if fn then
						local hits = {}
						for _, c in ipairs(consts(fn)) do
							if interesting(c) then
								hits[#hits + 1] = c
							end
						end
						if #hits > 0 or interesting(label) then
							shown = shown + 1
							if shown <= 25 then
								print("[probe] tombol", d.Name, "| teks:", label, "| konstanta:", table.concat(hits, ", "))
							end
						end
					end
				end
			end
		end
	end
end
print("[probe] total tombol cocok:", shown)
print("[probe] selesai. Buka menu olahnya dulu kalau hasilnya kosong, lalu execute lagi.")
