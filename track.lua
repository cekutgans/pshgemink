-- track.lua v2 -- pengawas inventory + teks GUI + remote (buat lacak bibit)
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
	local texts = {}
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
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				texts[d] = d.Text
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
	return cur, vals, texts
end

local function ser(v, depth)
	local t = typeof(v)
	if t == "string" then
		return '"' .. v .. '"'
	end
	if t == "number" or t == "boolean" then
		return tostring(v)
	end
	if t == "Instance" then
		return "<" .. v.ClassName .. ":" .. v.Name .. ">"
	end
	if t == "table" then
		if depth > 1 then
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
	end
	return "<" .. t .. ">"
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

local lastFire = {}
local remoteCount = 0
for _, d in ipairs(RS:GetDescendants()) do
	if d:IsA("RemoteEvent") then
		remoteCount = remoteCount + 1
		d.OnClientEvent:Connect(function(...)
			if not alive() then
				return
			end
			local args = { ... }
			local hasTable = false
			local parts = {}
			for i, a in ipairs(args) do
				if typeof(a) == "table" then
					hasTable = true
				end
				parts[i] = ser(a, 0)
			end
			local joined = table.concat(parts, " | ")
			local low = joined:lower()
			local interesting = hasTable or low:find("bibit", 1, true) or low:find("benih", 1, true)
				or low:find("seed", 1, true) or low:find("biji", 1, true) or low:find("inv", 1, true)
				or low:find("item", 1, true) or low:find("tas", 1, true)
			if not interesting then
				return
			end
			local now = tick()
			if lastFire[d] and now - lastFire[d] < 3 then
				return
			end
			lastFire[d] = now
			print("[track] Remote:", d.Name, joined)
		end)
	end
end
print("[track] Remote listener aktif di", remoteCount, "remote.")
print("[track] Pengawas aktif. Beli bibit di shop, perubahannya muncul di sini.")

local seen, seenVals, seenTexts = snapshot()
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

-- v3: hook FireServer/InvokeServer (client -> server)
local hookOk = false
local lastSend = {}
local function logSend(self, method, ...)
	local ok, line = pcall(function()
		local args = { ... }
		local parts = {}
		for i, a in ipairs(args) do
			parts[i] = ser(a, 0)
		end
		return method .. " " .. self:GetFullName() .. " | " .. table.concat(parts, " | ")
	end)
	if not ok or not line then
		return
	end
	local now = tick()
	if lastSend[line] and now - lastSend[line] < 2 then
		return
	end
	lastSend[line] = now
	print("[track] RemoteKirim:", line)
end
pcall(function()
	if hookmetamethod and newcclosure and getnamecallmethod then
		local old
		old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if alive() and (method == "FireServer" or method == "InvokeServer") then
				logSend(self, method, ...)
			end
			return old(self, ...)
		end))
		hookOk = true
	end
end)
if not hookOk then
	pcall(function()
		local mt = getrawmetatable(game)
		local old = mt.__namecall
		setreadonly(mt, false)
		mt.__namecall = newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if alive() and (method == "FireServer" or method == "InvokeServer") then
				logSend(self, method, ...)
			end
			return old(self, ...)
		end)
		setreadonly(mt, true)
		hookOk = true
	end)
end
print("[track] Hook remote kirim:", hookOk and "AKTIF" or "GAGAL")

while alive() do
	task.wait(1.5)
	local ok, err = pcall(function()
		local cur, vals, texts = snapshot()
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
		local textPrints = 0
		for inst, txt in pairs(texts) do
			if seenTexts[inst] ~= nil and seenTexts[inst] ~= txt then
				if txt:find("%d") or isSeedName(txt) or isSeedName(inst.Name) then
					textPrints = textPrints + 1
					if textPrints <= 15 then
						print("[track] Teks berubah:", inst:GetFullName(), "'" .. seenTexts[inst] .. "' -> '" .. txt .. "'")
					end
				end
			end
		end
		seen = cur
		seenVals = vals
		seenTexts = texts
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
