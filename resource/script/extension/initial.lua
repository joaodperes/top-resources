print("Initial.lua is now running!")

-- Extension Loader
--dofile(GetResPath("script/extension/custom_ai/init.lua"))
--dofile(GetResPath("script/extension/custom_ai/functions.lua"))
dofile(GetResPath("script/extension/spawner_core.lua"))
dofile(GetResPath("script/extension/spawn_config.lua")) 
--dofile(GetResPath("script/extension/ChaSay.lua"))

function split(str, delim, maxNb)
		-- Eliminate bad cases...
		if string.find(str, delim) == nil then
			return { str }
		end
		if maxNb == nil or maxNb < 1 then
			maxNb = 0    -- No limit
		end
		local result = {}
		local pat = "(.-)" .. delim .. "()"
		local nb = 0
		local lastPos
		for part, pos in string.gfind(str, pat) do
			nb = nb + 1
			result[nb] = part
			lastPos = pos
			if nb == maxNb then break end
		end
		-- Handle the last field
		if nb ~= maxNb then
			result[nb + 1] = string.sub(str, lastPos)
		end
		return result
end