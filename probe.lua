-- probe.lua v23 -- rekam argumen ShopBuy saat beli manual. Sekali pakai, habis itu rejoin.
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

local shopBuy = resolveRemote("ShopBuy")
print("[probe] ShopBuy:", shopBuy and shopBuy:GetFullName() or "TIDAK KETEMU")
if not shopBuy then
	return
end

if not hookmetamethod then
	print("[probe] hookmetamethod tidak tersedia di executor ini")
	return
end

local old
old = hookmetamethod(game, "__namecall", function(self, ...)
	local method = getnamecallmethod and getnamecallmethod() or "?"
	if self == shopBuy then
		local args = { ... }
		local parts = {}
		for i, a in ipairs(args) do
			if type(a) == "table" then
				local tp = {}
				for k, v in pairs(a) do
					tp[#tp + 1] = tostring(k) .. "=" .. tostring(v)
				end
				parts[#parts + 1] = "{" .. table.concat(tp, ", ") .. "}"
			else
				parts[#parts + 1] = typeof(a) .. ":" .. tostring(a)
			end
		end
		print("[probe] ShopBuy dipanggil method:", method, "| args:", table.concat(parts, " , "))
		local res = { old(self, ...) }
		local rp = {}
		for i, r in ipairs(res) do
			if type(r) == "table" then
				local tp = {}
				for k, v in pairs(r) do
					tp[#tp + 1] = tostring(k) .. "=" .. tostring(v)
				end
				rp[#rp + 1] = "{" .. table.concat(tp, ", ") .. "}"
			else
				rp[#rp + 1] = typeof(r) .. ":" .. tostring(r)
			end
		end
		print("[probe] ShopBuy hasil:", table.concat(rp, " , "))
		return unpack(res)
	end
	return old(self, ...)
end)
print("[probe] perekam ShopBuy aktif. Sekarang beli manual 1 bibit di toko.")
