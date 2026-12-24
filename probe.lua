-- probe.lua v42 -- tes format OlahMulai papan. Berdiri dekat meja, bahan kayu siap.
local RS = game:GetService("ReplicatedStorage")
local remote, poll

local reg = RS:FindFirstChild("RemoteRegistry")
if reg then
	local ok, mod = pcall(require, reg)
	if ok and type(mod) == "table" then
		local getter = mod.get or mod.cari
		if getter then
			local ok2, r = pcall(getter, "OlahMulai")
			if ok2 and typeof(r) == "Instance" then remote = r end
			local ok3, p = pcall(getter, "OlahPoll")
			if ok3 and typeof(p) == "Instance" then poll = p end
		end
	end
end

if not remote then
	print("[probe] OlahMulai tidak ketemu.")
	return
end

local function show(label, ...)
	local args = { ... }
	local ok, res = pcall(function()
		return remote:InvokeServer(table.unpack(args))
	end)
	local parts = {}
	if type(res) == "table" then
		for k, v in pairs(res) do
			parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
		end
	else
		parts[1] = tostring(res)
	end
	print("[probe]", label, "| ok:", tostring(ok), "| hasil:", table.concat(parts, ", "))
	return ok and type(res) == "table" and res.ok
end

if poll then
	local ok, res = pcall(function() return poll:InvokeServer() end)
	local parts = {}
	if type(res) == "table" then
		for k, v in pairs(res) do
			if type(v) ~= "table" then
				parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end
	end
	print("[probe] OlahPoll ok:", tostring(ok), "| hasil:", table.concat(parts, ", "))
end

if show("PapanKayu,1", "PapanKayu", 1) then
	print("[probe] format ketemu: PapanKayu,1")
elseif show("Olah,PapanKayu", "Olah", "PapanKayu") then
	print("[probe] format ketemu: Olah,PapanKayu")
elseif show("Olah,PapanKayu,1", "Olah", "PapanKayu", 1) then
	print("[probe] format ketemu: Olah,PapanKayu,1")
elseif show("PapanKayu", "PapanKayu") then
	print("[probe] format ketemu: PapanKayu")
else
	print("[probe] semua format ditolak, screenshot hasilnya.")
end
print("[probe] selesai.")
