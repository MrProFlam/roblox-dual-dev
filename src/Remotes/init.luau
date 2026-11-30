-- FROZEN CONTRACT - integrator-owned. Do not edit from a /pc1 or /pc2 run.
-- The server creates the registered remotes at startup; clients only read them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Shared.remotes)

local container = script

for _, name in pairs(Remotes.Events) do
	if not container:FindFirstChild(name) then
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = container
	end
end

for _, name in pairs(Remotes.Functions) do
	if not container:FindFirstChild(name) then
		local remoteFunction = Instance.new("RemoteFunction")
		remoteFunction.Name = name
		remoteFunction.Parent = container
	end
end

return container
