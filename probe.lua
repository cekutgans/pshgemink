-- probe.lua v41 -- handler tombol TempaGui/PengolahanGui. Read-only, pendek.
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

local function ups(fn)
	local out = {}
	if getupvalues then
		local ok, us = pcall(getupvalues, fn)
		if ok and us then
			for _, u in ipairs(us) do
				if type(u) == "string" and u ~= "" then
					out[#out + 1] = u
				end
			end
		end
	end
	return out
end

for _, guiName in ipairs({ "TempaGui", "PengolahanGui" }) do
	local root = gui:FindFirstChild(guiName)
	if root then
		print("[probe] GUI:", guiName)
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("GuiButton") then
				local label = d:IsA("TextButton") and d.Text or ""
				local nama = d:FindFirstChild("Nama")
				local namaText = nama and nama:IsA("TextLabel") and nama.Text or ""
				if getconnections then
					for _, signal in ipairs({ d.MouseButton1Click, d.Activated }) do
						local ok, conns = pcall(getconnections, signal)
						if ok and conns then
							for _, conn in ipairs(conns) do
								local fn = conn.Function
								if fn then
									print("[probe] tombol", d.Name, "| teks:", label, namaText,
										"| konstanta:", table.concat(consts(fn), ", "),
										"| upvalue:", table.concat(ups(fn), ", "))
								end
							end
						end
					end
				end
			end
		end
	end
end
print("[probe] selesai.")
