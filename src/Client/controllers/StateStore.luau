-- Pure state container and local broadcaster. No Roblox services: Lune can test it directly.
local StateStore = {}
StateStore.__index = StateStore

function StateStore.new()
	local self = {
		state = nil,
		events = {},
	}
	return setmetatable(self, StateStore)
end

function StateStore:Get()
	return self.state
end

function StateStore:Set(state)
	self.state = state
	self:Emit("StateChanged", state)
end

function StateStore:Patch(patch)
	local state = self.state
	if not state then
		return nil
	end
	for key, value in pairs(patch) do
		state[key] = value
	end
	self:Emit("StateChanged", state)
	return state
end

function StateStore:Subscribe(listener)
	return self:On("StateChanged", listener)
end

function StateStore:On(event, listener)
	local bucket = self.events[event]
	if not bucket then
		bucket = {}
		self.events[event] = bucket
	end
	table.insert(bucket, listener)

	return function()
		for index, candidate in ipairs(bucket) do
			if candidate == listener then
				table.remove(bucket, index)
				return
			end
		end
	end
end

function StateStore:Emit(event, payload)
	local bucket = self.events[event]
	if not bucket then
		return
	end
	for _, listener in ipairs(table.clone(bucket)) do
		listener(payload)
	end
end

return StateStore
