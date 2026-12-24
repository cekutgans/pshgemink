-- probe.lua v51 -- isi antrian.Meja dari TempaState. Read-only, pendek.
local RS = game:GetService("ReplicatedStorage")
local state

local reg = RS:FindFirstChild("RemoteRegistry")
if reg then
	local ok, mod = pcall(require, reg)
	if ok and type(mod) == "table" then
		local getter = mod.get or mod.cari
		if getter then
			local ok3, s = pcall(getter, "TempaState")
			if ok3 and typeof(s) == "Instance" then state = s end
		end
	end
end

local function dump(label, t, depth)
	if type(t) ~= "table" then
		print("[probe]", label, "=", typeof(t) .. ":" .. tostring(t))
		return
	end
	for k, v in pairs(t) do
		if type(v) == "table" and depth < 3 then
			dump(label .. "." .. tostring(k), v, depth + 1)
		else
			print("[probe]", label .. "." .. tostring(k), "=", typeof(v) .. ":" .. tostring(v))
		end
	end
end

if state and state:IsA("RemoteEvent") then
	state.OnClientEvent:Connect(function(s)
		if type(s) == "table" then
			print("[probe] now:", tostring(s.now), "| slot.Meja:", tostring(type(s.slot) == "table" and s.slot.Meja))
			if type(s.antrian) == "table" then
				dump("antrian", s.antrian, 0)
			else
				print("[probe] antrian kosong / bukan tabel")
			end
		end
	end)
	print("[probe] dengerin TempaState, buka menu tempa atau antre 1 biar state terkirim.")
else
	print("[probe] TempaState bukan RemoteEvent:", tostring(state))
end
