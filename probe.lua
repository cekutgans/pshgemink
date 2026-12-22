-- probe.lua v32 -- daftar pakan BabiConfig + rekam TasPegang masakan. Habis itu rejoin.
local RS = game:GetService("ReplicatedStorage")

local m = RS:FindFirstChild("BabiConfig")
if m then
	local ok, cfg = pcall(require, m)
	if ok and type(cfg) == "table" and type(cfg.Pakan) == "table" then
		for k, v in pairs(cfg.Pakan) do
			if type(v) == "table" then
				local parts = {}
				for kk, vv in pairs(v) do
					parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv)
				end
				print("[probe] pakan", tostring(k), ":", table.concat(parts, ", "))
			else
				print("[probe] pakan", tostring(k), "=", tostring(v))
			end
		end
	else
		print("[probe] BabiConfig.Pakan tidak ketemu:", tostring(cfg))
	end
end

local function resolveRemote(name)
	local reg = RS:FindFirstChild("RemoteRegistry")
	if not reg then
		return nil
	end
	local ok, mod = pcall(require, reg)
	if not ok or type(mod) ~= "table" then
		return nil
	end
	if typeof(mod[name]) == "Instance" then
		return mod[name]
	end
	local getter = mod.get or mod.cari
	if getter then
		local ok2, inst = pcall(getter, name)
		if ok2 and typeof(inst) == "Instance" then
			return inst
		end
		if getupvalues then
			local ok3, ups = pcall(getupvalues, getter)
			if ok3 and ups then
				for _, up in ipairs(ups) do
					if type(up) == "table" and typeof(up[name]) == "Instance" then
						return up[name]
					end
				end
			end
		end
	end
	return nil
end

local target = resolveRemote("TasPegang")
if target and hookmetamethod then
	local old
	old = hookmetamethod(game, "__namecall", function(self, ...)
		if self == target then
			local parts = {}
			for _, a in ipairs({ ... }) do
				parts[#parts + 1] = typeof(a) .. ":" .. tostring(a)
			end
			print("[probe] TasPegang args:", table.concat(parts, " , "))
		end
		return old(self, ...)
	end)
	print("[probe] perekam aktif. Sekarang pegang 1 MASAKAN pakan babi manual dari tas.")
end
