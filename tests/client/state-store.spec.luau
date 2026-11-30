local StateStore = require("../../src/Client/controllers/StateStore.luau")

local function testGetAndSet()
	local store = StateStore.new()
	assert(store:Get() == nil)
	store:Set({ cash = 10, phase = "Prep" })
	assert(store:Get().cash == 10)
	assert(store:Get().phase == "Prep")
end

local function testSubscribeAndDisconnect()
	local store = StateStore.new()
	local received = 0
	local disconnect = store:Subscribe(function()
		received += 1
	end)
	store:Set({ cash = 1 })
	store:Set({ cash = 2 })
	assert(received == 2)
	disconnect()
	store:Set({ cash = 3 })
	assert(received == 2)
end

local function testPatchPreservesOtherFields()
	local store = StateStore.new()
	store:Set({ cash = 5, phase = "Prep" })
	store:Patch({ cash = 9 })
	assert(store:Get().cash == 9)
	assert(store:Get().phase == "Prep")
end

local function testEventBroadcast()
	local store = StateStore.new()
	local announcements = {}
	store:On("Announcement", function(value)
		table.insert(announcements, value)
	end)
	store:Emit("Announcement", "Wave 1 incoming")
	assert(announcements[1] == "Wave 1 incoming")
end

return {
	testGetAndSet = testGetAndSet,
	testSubscribeAndDisconnect = testSubscribeAndDisconnect,
	testPatchPreservesOtherFields = testPatchPreservesOtherFields,
	testEventBroadcast = testEventBroadcast,
}
