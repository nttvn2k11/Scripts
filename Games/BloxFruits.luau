return function(fetcher, userSettings)
	local Package={
		Import=function(name)
			local ok, res = pcall(fetcher.load, "{Utils}BloxFruits/"..name..".luau")
			if ok then return res end
			return fetcher.load("{Utils}/"..name..".luau")
		end
	}
	local Module=fetcher.load("{Utils}BloxFruits/Module.luau")
	return Module(Package,userSettings)
end
