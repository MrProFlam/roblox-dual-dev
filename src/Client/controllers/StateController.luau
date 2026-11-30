-- Owns every server -> client remote. Other controllers read state through Get()
-- and listen through On(); only input controllers use GetRemote() to send intents.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Container = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = require(Shared:WaitForChild("remotes"))
local StateStore = require(script.Parent.StateStore)

local StateController = {}

local STATE_EVENTS = {
	"StateUpdated",
	"PhaseChanged",
	"CashChanged",
	"Announcement",
	"PowerUnlocked",
	"HitFeedback",
	"AbilityActivated",
	"EnemySnapshot",
	"PlayerVitals",
}

local store = StateStore.new()
local remotes = {}
local started = false

local function waitForRemotes()
	for _, name in pairs(Remotes.Events) do
		remotes[name] = Container:WaitForChild(name)
	end
	for _, name in pairs(Remotes.Functions) do
		remotes[name] = Container:WaitForChild(name)
	end
end

local function applyStateEvent(name, payload)
	if name == "StateUpdated" and type(payload) == "table" then
		store:Set(payload)
	elseif name == "PhaseChanged" then
		local phase = if type(payload) == "table" then payload.phase else payload
		store:Patch({ phase = phase })
	elseif name == "CashChanged" then
		local cash = if type(payload) == "table" then payload.cash else payload
		store:Patch({ cash = cash })
	end
end

local function connectEvents()
	for _, name in STATE_EVENTS do
		remotes[name].OnClientEvent:Connect(function(payload)
			applyStateEvent(name, payload)
			store:Emit(name, payload)
		end)
	end
end

function StateController.Start()
	if started then
		return
	end
	started = true
	waitForRemotes()
	connectEvents()

	local initialState = remotes[Remotes.Functions.GetState]:InvokeServer()
	if type(initialState) == "table" then
		store:Set(initialState)
	end
end

function StateController.Get()
	return store:Get()
end

function StateController.OnStateChanged(listener)
	return store:Subscribe(listener)
end

function StateController.On(event, listener)
	return store:On(event, listener)
end

-- Intent remotes only: SelectHero, RequestUpgrade, UseAbility, RequestReset.
function StateController.GetRemote(name)
	return remotes[name]
end

return StateController
