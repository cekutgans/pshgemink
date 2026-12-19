-- probe.lua v29 -- rekam TasPegang saja saat pegang telur manual dari tas. Habis itu rejoin.
local RS = game:GetService("ReplicatedStorage")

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
print("[probe] TasPegang:", target and target:GetFullName() or "TIDAK KETEMU")
if not target or not hookmetamethod then
	return
end

local old
old = hookmetamethod(game, "__namecall", function(self, ...)
	if self == target then
		local method = getnamecallmethod and getnamecallmethod() or "?"
		local parts = {}
		for _, a in ipairs({ ... }) do
			parts[#parts + 1] = typeof(a) .. ":" .. tostring(a)
		end
		print("[probe] TasPegang method:", method, "| args:", table.concat(parts, " , "))
	end
	return old(self, ...)
end)
print("[probe] perekam aktif. Sekarang pegang TELUR manual dari tas.")
