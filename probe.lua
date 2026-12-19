-- probe.lua v26 -- rekam KandangAksi + AyamConfirm saat tetas/panen manual. Sekali pakai, habis itu rejoin.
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

local targets = {}
for _, name in ipairs({ "KandangAksi", "AyamConfirm" }) do
	local inst = resolveRemote(name)
	print("[probe]", name .. ":", inst and inst:GetFullName() or "TIDAK KETEMU")
	if inst then
		targets[inst] = name
	end
end
if not next(targets) then
	return
end
if not hookmetamethod then
	print("[probe] hookmetamethod tidak tersedia")
	return
end

local function fmt(v)
	if type(v) == "table" then
		local tp = {}
		for k, val in pairs(v) do
			tp[#tp + 1] = tostring(k) .. "=" .. tostring(val)
		end
		return "{" .. table.concat(tp, ", ") .. "}"
	end
	return typeof(v) .. ":" .. tostring(v)
end

local old
old = hookmetamethod(game, "__namecall", function(self, ...)
	local name = targets[self]
	if name then
		local method = getnamecallmethod and getnamecallmethod() or "?"
		local parts = {}
		for _, a in ipairs({ ... }) do
			parts[#parts + 1] = fmt(a)
		end
		print("[probe]", name, "method:", method, "| args:", table.concat(parts, " , "))
	end
	return old(self, ...)
end)
print("[probe] perekam aktif. Sekarang tetaskan 1 telur manual, terus panen 1 ayam dewasa kalau ada.")
