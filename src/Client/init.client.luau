-- Client entry point - PC2 owns this file.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

-- Controllers are registered here as [CLIENT] tasks are implemented.
-- Send intents through Remotes; never decide authoritative state locally.
