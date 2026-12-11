-- probe.lua v11 -- TANPA mouse. Bongkar slot + handler, tes invoke pegang varian argumen.
local plr = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local gui = plr:FindFirstChild("PlayerGui")
local bp = gui and gui:FindFirstChild("BackpackGui")
if not bp then
	print("[probe] BackpackGui tidak ketemu")
	return
end

local function ser(v)
	local t = typeof(v)
	if t == "Instance" then
		return v.ClassName .. " " .. v:GetFullName()
	elseif t == "string" then
		return '"' .. v .. '"'
	elseif t == "table" then
		local parts = {}
		local n = 0
		for k, val in pairs(v) do
			n = n + 1
			if n > 10 then
				parts[#parts + 1] = "..."
				break
			end
			parts[#parts + 1] = tostring(k) .. "=" .. ser(val)
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	else
		return tostring(v)
	end
end

local slotBtn = nil
for _, d in ipairs(bp:GetDescendants()) do
	if d.Name == "ToolName" and (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:find("Bibit Jeruk", 1, true) then
		local p = d.Parent
		while p and p ~= bp do
			if p:IsA("TextButton") or p:IsA("ImageButton") then
				slotBtn = p
				break
			end
			p = p.Parent
		end
		break
	end
end
print("[probe] Slot Jeruk:", slotBtn and slotBtn:GetFullName() or "TIDAK KETEMU")
if not slotBtn then
	return
end

print("[probe] === Atribut slot + anaknya ===")
local function dumpAttrs(inst, label)
	local parts = {}
	for k, v in pairs(inst:GetAttributes()) do
		parts[#parts + 1] = k .. "=" .. tostring(v)
	end
	print("[probe]", label, inst.ClassName, inst.Name, "| Attr:", #parts > 0 and table.concat(parts, " ") or "-")
end
dumpAttrs(slotBtn, "slot")
for _, ch in ipairs(slotBtn:GetDescendants()) do
	local extra = ""
	if ch:IsA("TextLabel") or ch:IsA("TextButton") then
		extra = " | Text=" .. tostring(ch.Text)
	end
	dumpAttrs(ch, " anak")
	if extra ~= "" then
		print("[probe]   ", extra)
	end
end

print("[probe] === Upvalue + constant handler klik ===")
if getconnections then
	for _, evName in ipairs({ "MouseButton1Click", "Activated" }) do
		local ok, cons = pcall(function()
			return getconnections(slotBtn[evName])
		end)
		if ok and cons then
			for i, c in ipairs(cons) do
				print("[probe] Event", evName, "handler", i)
				local fn = c.Function
				if fn and getupvalues then
					local ok2, ups = pcall(getupvalues, fn)
					if ok2 and ups then
						for k, v in pairs(ups) do
							print("[probe]  upvalue", tostring(k), "=", ser(v))
						end
					else
						print("[probe]  upvalue gagal dibaca")
					end
				end
				if fn and getconstants then
					local ok3, consts = pcall(getconstants, fn)
					if ok3 and consts then
						for k, v in pairs(consts) do
							print("[probe]  constant", tostring(k), "=", ser(v))
						end
					else
						print("[probe]  constant gagal dibaca")
					end
				end
			end
		end
	end
end

print("[probe] === Tes invoke pegang varian argumen ===")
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
print("[probe] Remote pegang:", remote and (remote.ClassName .. " " .. remote:GetFullName()) or "TIDAK KETEMU")
local function checkTool(label)
	task.wait(0.8)
	local char = plr.Character
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") and ch:GetAttribute("IsSeed") then
				print("[probe]", label, "BERHASIL kepegang:", ch.Name)
				return true
			end
		end
	end
	print("[probe]", label, "belum kepegang")
	return false
end
if remote then
	for _, arg in ipairs({ "bibit:Jeruk", "Jeruk", "Bibit Jeruk" }) do
		local ok, res = pcall(function()
			return remote:InvokeServer("pegang", arg)
		end)
		print("[probe] Invoke pegang,", arg, "->", ok and ser(res) or ("ERROR " .. tostring(res)))
		if checkTool("arg " .. arg .. ":") then
			break
		end
	end
end
print("[probe] selesai.")
