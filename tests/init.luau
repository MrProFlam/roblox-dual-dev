-- Lune test suite entry point. Run with `lune run tests` from the project root.
-- Discovers *.spec.luau / *.spec.lua under tests/ and calls the functions a spec exports.
local fs = require("@lune/fs")

local function join(left, right)
	return left .. "/" .. right
end

local function collectSpecs(directory, requirePrefix, specs)
	for _, name in fs.readDir(directory) do
		local fullPath = join(directory, name)
		if fs.isDir(fullPath) then
			collectSpecs(fullPath, join(requirePrefix, name), specs)
		elseif name:match("%.spec%.luau$") or name:match("%.spec%.lua$") then
			table.insert(specs, join(requirePrefix, name))
		end
	end
end

local specs = {}
-- Lune resolves require() from the project root, so keep the ./tests prefix.
-- Dotted spec filenames must drop the ".luau" suffix before requiring.
collectSpecs("tests", "./tests", specs)
table.sort(specs)

local passed = 0
local failed = 0

for _, specPath in specs do
	local modulePath = specPath:gsub("%.luau$", ""):gsub("%.lua$", "")
	local loaded, spec = pcall(require, modulePath)
	if not loaded then
		print(("FAIL %s: %s"):format(modulePath, tostring(spec)))
		failed += 1
	elseif type(spec) == "table" then
		for name, test in pairs(spec) do
			if type(test) == "function" and name:match("^test") then
				local ok, err = pcall(test)
				if ok then
					passed += 1
				else
					print(("FAIL %s::%s: %s"):format(specPath, name, tostring(err)))
					failed += 1
				end
			end
		end
	end
end

print(("Tests: %d passed, %d failed (%d spec files)"):format(passed, failed, #specs))
if failed > 0 then
	error("Test suite failed")
end
