-- Bundled by luabundle {"version":"1.7.0"}
local __bundle_require, __bundle_loaded, __bundle_register, __bundle_modules = (function(superRequire)
	local loadingPlaceholder = {[{}] = true}

	local register
	local modules = {}

	local require
	local loaded = {}

	register = function(name, body)
		if not modules[name] then
			modules[name] = body
		end
	end

	require = function(name)
		local loadedModule = loaded[name]

		if loadedModule then
			if loadedModule == loadingPlaceholder then
				return nil
			end
		else
			if not modules[name] then
				if not superRequire then
					local identifier = type(name) == 'string' and '\"' .. name .. '\"' or tostring(name)
					error('Tried to require ' .. identifier .. ', but no such module has been registered')
				else
					return superRequire(name)
				end
			end

			loaded[name] = loadingPlaceholder
			loadedModule = modules[name](require, loaded, register, modules)
			loaded[name] = loadedModule
		end

		return loadedModule
	end

	return require, loaded, register, modules
end)(nil)
__bundle_register("__root", function(require, _LOADED, __bundle_register, __bundle_modules)
require("nazgul")
end)
__bundle_register("nazgul", function(require, _LOADED, __bundle_register, __bundle_modules)
SNAP_POINTS = {
  {
    position = {
      x = -0.04161887988448143,
      y = 0.20932565629482269,
      z = 0.72630321979522705
    },
    rotation = {
      x = -1.8489874946681084e-06,
      y = 359.95547485351563,
      z = 3.2349967113987077e-06
    },
    rotation_snap = true,
    tags = {
      "Power Token"
    },
    token_guid = ""
  }
}

function getPowerTokenGuid()
    for _, snap in ipairs(SNAP_POINTS) do
        if snap.token_guid ~= "" then
            return snap.token_guid
        end
    end
    return nil
end
end)
return __bundle_require("__root")