-- FROZEN CONTRACT - integrator-owned. Do not edit from a /pc1 or /pc2 run.
-- Creates every remote declared in Shared/remotes.luau so both sides can WaitForChild them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Shared.remotes)

local container = script

local function ensure(className: string, name: string)
	local existing = container:FindFirstChild(name)
	if existing then
		assert(existing:IsA(className), ("Remote %s has unexpected class %s"):format(name, existing.ClassName))
		return existing
	end
	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = container
	return instance
end

for _, name in pairs(Remotes.Events) do
	ensure("RemoteEvent", name)
end
for _, name in pairs(Remotes.Functions) do
	ensure("RemoteFunction", name)
end

return container
