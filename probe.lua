-- probe.lua v2 -- tanpa hook. Dump isi GUI tas + tes pegang bibit.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")

local function ser(v, depth)
	depth = depth or 0
	local t = typeof(v)
	if t == "table" then
		if depth >= 2 then
			return "{...}"
		end
		local parts = {}
		local n = 0
		for k, val in pairs(v) do
			n = n + 1
			if n > 12 then
				parts[#parts + 1] = "..."
				break
			end
			parts[#parts + 1] = tostring(k) .. "=" .. ser(val, depth + 1)
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	elseif t == "Instance" then
		return "<" .. v.ClassName .. " " .. v:GetFullName() .. ">"
	elseif t == "string" then
		return '"' .. v .. '"'
	else
		return tostring(v)
	end
end

local function rel(inst)
	local p = inst:GetFullName()
	local prefix = "Players." .. plr.Name .. ".PlayerGui."
	if p:sub(1, #prefix) == prefix then
		return p:sub(#prefix + 1)
	end
	return p
end

-- 1) dump semua teks di BackpackGui
print("[probe] === Teks di BackpackGui (buka panel tas dulu!) ===")
local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
local shown = 0
if bp then
	for _, d in ipairs(bp:GetDescendants()) do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text and d.Text ~= "" then
			shown = shown + 1
			if shown <= 60 then
				print("[probe] T:", rel(d), "|", d.Text)
			end
		end
	end
else
	print("[probe] BackpackGui tidak ketemu")
end
print("[probe] total teks:", shown)

-- 2) frame di BackpackGui yang punya atribut
print("[probe] === Frame beratribut di BackpackGui ===")
local fshown = 0
if bp then
	for _, d in ipairs(bp:GetDescendants()) do
		if d:IsA("GuiObject") then
			local attrs = d:GetAttributes()
			local parts = {}
			for k, v in pairs(attrs) do
				parts[#parts + 1] = k .. "=" .. tostring(v)
			end
			if #parts > 0 then
				fshown = fshown + 1
				if fshown <= 40 then
					print("[probe] F:", rel(d), "|", table.concat(parts, " "))
				end
			end
		end
	end
end
print("[probe] total frame beratribut:", fshown)

-- 3) remote pegang + probe perintah + tes pegang Jagung
local remote = nil
local folder = RS:FindFirstChild("rc52230850ffe4e93bb1e2f3ec18651aa")
if folder then
	remote = folder:FindFirstChild("r84bca81053b7441eb996d0558353fa92")
end
if not remote then
	for _, d in ipairs(RS:GetDescendants()) do
		if d.Name == "r84bca81053b7441eb996d0558353fa92" then
			remote = d
			break
		end
	end
end
print("[probe] remote pegang:", remote and (remote.ClassName .. " " .. remote:GetFullName()) or "TIDAK KETEMU")
if not remote then
	return
end
for _, cmd in ipairs({ "info", "daftar", "list", "data", "tas" }) do
	local ok, res = pcall(function()
		return remote:InvokeServer(cmd)
	end)
	print("[probe] Invoke", cmd, "->", ok and ser(res) or ("ERROR: " .. tostring(res)))
	task.wait(0.3)
end
print("[probe] === Tes pegang bibit:Jagung ===")
local ok, res = pcall(function()
	return remote:InvokeServer("pegang", "bibit:Jagung")
end)
print("[probe] pegang ->", ok and ser(res) or ("ERROR: " .. tostring(res)))
task.wait(1)
local char = plr.Character
if char then
	for _, ch in ipairs(char:GetChildren()) do
		if ch:IsA("Tool") then
			local attrs = {}
			for k, v in pairs(ch:GetAttributes()) do
				attrs[#attrs + 1] = k .. "=" .. tostring(v)
			end
			print("[probe] Tool di karakter:", ch.Name, "| Attr:", table.concat(attrs, " "))
		end
	end
end
print("[probe] selesai.")
