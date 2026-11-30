-- Builds the playable world at runtime: baseplate, hero plaza, spawn point,
-- and a procedural city skyline. All parts are built-in Roblox instances.

local WorldService = {}
local started = false

local CENTER_X = 40
local CENTER_Z = 20
local BUILDING_COUNT = 28

local function part(name, size, position, color, material, parent)
	local instance = Instance.new("Part")
	instance.Name = name
	instance.Size = size
	instance.Position = position
	instance.Color = color
	instance.Material = material or Enum.Material.SmoothPlastic
	instance.Anchored = true
	instance.Parent = parent
	return instance
end

local function buildBaseplate(folder)
	part(
		"Baseplate",
		Vector3.new(400, 1, 400),
		Vector3.new(CENTER_X, -0.5, CENTER_Z),
		Color3.fromRGB(45, 50, 62),
		Enum.Material.Ground,
		folder
	)
	part(
		"RoadX",
		Vector3.new(300, 0.2, 12),
		Vector3.new(40, 0.05, 20),
		Color3.fromRGB(28, 30, 36),
		Enum.Material.Asphalt,
		folder
	)
	part(
		"RoadZ",
		Vector3.new(12, 0.2, 300),
		Vector3.new(80, 0.05, 20),
		Color3.fromRGB(28, 30, 36),
		Enum.Material.Asphalt,
		folder
	)
end

local function buildPlaza(folder)
	part(
		"HeroPlaza",
		Vector3.new(46, 0.6, 46),
		Vector3.new(0, 0.3, 0),
		Color3.fromRGB(60, 70, 95),
		Enum.Material.Concrete,
		folder
	)

	for i = 1, 8 do
		local angle = (i / 8) * math.pi * 2
		local x = math.cos(angle) * 19
		local z = math.sin(angle) * 19
		part(
			"PlazaPillar" .. i,
			Vector3.new(2, 10, 2),
			Vector3.new(x, 5.5, z),
			Color3.fromRGB(220, 190, 90),
			Enum.Material.Metal,
			folder
		)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "HeroSpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 1, 0)
	spawn.Anchored = true
	spawn.Enabled = true
	spawn.Duration = 0
	spawn.Parent = folder

	local sign = part(
		"HeroSelectSign",
		Vector3.new(24, 4, 1),
		Vector3.new(0, 12, -21),
		Color3.fromRGB(20, 25, 40),
		Enum.Material.SmoothPlastic,
		folder
	)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromOffset(400, 70)
	gui.StudsOffset = Vector3.new(0, 0, 0)
	gui.AlwaysOnTop = true
	gui.Parent = sign

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "CHOOSE YOUR HERO"
	label.TextColor3 = Color3.fromRGB(255, 215, 110)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
end

local function buildCity(folder, WorldMath)
	for i = 1, BUILDING_COUNT do
		local height = WorldMath.BuildingHeight(i)
		local width = WorldMath.BuildingWidth(i)
		local x, z = WorldMath.BuildingPosition(i, BUILDING_COUNT, CENTER_X, CENTER_Z, 125)
		local shade = 35 + ((i * 17) % 45)
		part(
			"Building" .. i,
			Vector3.new(width, height, width),
			Vector3.new(x, height / 2, z),
			Color3.fromRGB(shade, shade + 8, shade + 20),
			Enum.Material.Concrete,
			folder
		)
		part(
			"BuildingWindow" .. i,
			Vector3.new(width + 0.2, 1, width + 0.2),
			Vector3.new(x, height * 0.6, z),
			Color3.fromRGB(255, 220, 140),
			Enum.Material.Neon,
			folder
		)
	end
end

function WorldService.Start(WorldMath)
	if started then
		return
	end
	started = true

	local folder = workspace:FindFirstChild("World")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "World"
		folder.Parent = workspace
	end

	buildBaseplate(folder)
	buildPlaza(folder)
	buildCity(folder, WorldMath or require(script.Parent.Parent.util.WorldMath))
end

return WorldService
