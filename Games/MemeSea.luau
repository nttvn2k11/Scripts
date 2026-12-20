return function(fetcher, settings)
	local Package={
		Import=function(name)
			local candidates = {
				"{Utils}BloxFruits/"..name..".luau",
				"{Utils}MemeSea/"..name..".luau",
				"{Utils}/"..name..".luau",
			}
			for _, path in ipairs(candidates) do
				local ok, res = pcall(fetcher.load, path)
				if ok then return res end
			end
			return fetcher.load(candidates[1])
		end
	}
	local Module=fetcher.load("{Utils}MemeSea/Module.luau")
	return Module(Package,settings)
end
