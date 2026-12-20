return function(fetcher, settings)
	local Package={
		Import=function(name)
			local ok, res = pcall(fetcher.load, "{Utils}MemeSea/"..name..".luau")
			if ok then return res end
			return fetcher.load("{Utils}/"..name..".luau")
		end
	}
	local Module=fetcher.load("{Utils}MemeSea/Module.luau")
	return Module(Package,settings)
end
