-- track.lua -- pengawas perubahan inventory (standalone, buat lacak bibit)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer

getgenv().PshTrackRun = (getgenv().PshTrackRun or 0) + 1
local runId = getgenv().PshTrackRun
local function alive()
	return getgenv().PshTrackRun == runId
end

local function attrStr(inst)
	local s = ""
	local ok, attrs = pcall(function()
		return inst:GetAttributes()
	end)
	if ok then
		for k, v in pairs(attrs) do
			s = s .. " " .. k .. "=" .. tostring(v)
		end
	end
	if s == "" then
		return "-"
	end
	return s
end

local function isSeedName(name)
	local n = name:lower()
	return n:find("bibit", 1, true) or n:find("benih", 1, true) or n:find("seed", 1, true) or n:find("biji", 1, true)
end

local function snapshot()
	local cur = {}
	local vals = {}
	local function track(inst)
		cur[inst] = true
		if inst:IsA("ValueBase") then
			vals[inst] = inst.Value
		end
	end
	local function addChildren(root, toolsOnly)
		if not root then
			return
		end
		for _, ch in ipairs(root:GetChildren()) do
			if not toolsOnly or ch:IsA("Tool") then
				track(ch)
			end
		end
	end
	addChildren(plr:FindFirstChildOfClass("Backpack"), false)
	addChildren(plr.Character, true)
	addChildren(plr:FindFirstChild("PlayerGui"), false)
	local gui = plr:FindFirstChild("PlayerGui")
	if gui then
		for _, d in ipairs(gui:GetDescendants()) do
			if isSeedName(d.Name) then
				track(d)
			end
		end
	end
	for _, ch in ipairs(plr:GetChildren()) do
		track(ch)
		if ch:IsA("Folder") or ch:IsA("Configuration") then
			addChildren(ch, false)
		end
	end
	for _, ch in ipairs(RS:GetChildren()) do
		local n = ch.Name:lower()
		if n:find(plr.Name:lower(), 1, true) or n:find(tostring(plr.UserId), 1, true) then
			track(ch)
			addChildren(ch, false)
		end
	end
	return cur, vals
end

print("[track] Isi Backpack sekarang:")
local bp = plr:FindFirstChildOfClass("Backpack")
if bp then
	for _, ch in ipairs(bp:GetChildren()) do
		print("[track]  ", ch.ClassName, ch.Name, "| Attr:", attrStr(ch))
	end
end
print("[track] Anak Player:")
for _, ch in ipairs(plr:GetChildren()) do
	print("[track]  ", ch.ClassName, ch.Name)
end
print("[track] Anak ReplicatedStorage:")
for _, ch in ipairs(RS:GetChildren()) do
	print("[track]  ", ch.ClassName, ch.Name)
end
print("[track] Pengawas aktif. Beli bibit di shop, perubahannya muncul di sini.")

local seen, seenVals = snapshot()
local pattr = plr:GetAttributes()
local noisy = { "coin", "uang", "money", "cash", "saldo", "stamina", "energi", "health" }
local function isNoisy(k)
	local lk = k:lower()
	for _, w in ipairs(noisy) do
		if lk:find(w, 1, true) then
			return true
		end
	end
	return false
end

while alive() do
	task.wait(1.5)
	local ok, err = pcall(function()
		local cur, vals = snapshot()
		for inst in pairs(cur) do
			if not seen[inst] then
				print("[track] BARU:", inst.ClassName, inst:GetFullName(), "| Attr:", attrStr(inst))
			end
		end
		for inst in pairs(seen) do
			if not cur[inst] then
				print("[track] HILANG:", inst.ClassName, inst.Name)
			end
		end
		for inst, v in pairs(vals) do
			if seenVals[inst] ~= nil and seenVals[inst] ~= v and not isNoisy(inst.Name) then
				print("[track] Nilai berubah:", inst:GetFullName(), tostring(seenVals[inst]), "->", tostring(v))
			end
		end
		seen = cur
		seenVals = vals
		local na = plr:GetAttributes()
		for k, v in pairs(na) do
			if pattr[k] ~= v and not isNoisy(k) then
				print("[track] Attr Player berubah:", k, tostring(pattr[k]), "->", tostring(v))
			end
		end
		pattr = na
	end)
	if not ok then
		print("[track] error:", err)
	end
end
