-- probe.lua v43 -- satu format saja: Olah,PapanKayu,1 setelah jeda. Dekat meja, kayu cukup.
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

print("[probe] nunggu 5 detik biar cooldown lewat...")
task.wait(5)

local ok, res = pcall(function()
	return remote:InvokeServer("Olah", "PapanKayu", 1)
end)
local parts = {}
if type(res) == "table" then
	for k, v in pairs(res) do
		parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
	end
else
	parts[1] = tostring(res)
end
print("[probe] Olah,PapanKayu,1 | ok:", tostring(ok), "| hasil:", table.concat(parts, ", "))

if poll then
	task.wait(1)
	local ok2, res2 = pcall(function() return poll:InvokeServer() end)
	local p2 = {}
	if type(res2) == "table" then
		for k, v in pairs(res2) do
			if type(v) ~= "table" then
				p2[#p2 + 1] = tostring(k) .. "=" .. tostring(v)
			else
				p2[#p2 + 1] = tostring(k) .. "={...}"
			end
		end
	end
	print("[probe] OlahPoll | ok:", tostring(ok2), "| hasil:", table.concat(p2, ", "))
end
print("[probe] selesai.")
