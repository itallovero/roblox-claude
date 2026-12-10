--!strict
-- Procedural map: space hub + player plots. Everything is built from primitive parts at runtime
-- (no external assets). Original work, EXP-002.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local ModelLibrary = require(script.Parent.ModelLibrary)

local World = {}

World.PLOT_COUNT = 8
World.RING_RADIUS = 115

export type Plot = {
	index: number,
	model: Model,
	origin: CFrame,
	slotPositions: { Vector3 },
	slotPads: { BasePart },
	sign: TextLabel,
	owner: Player?,
}

local plots: { Plot } = {}

local function part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	return p
end

local function buildLighting()
	Lighting.ClockTime = 0
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(80, 70, 120)
	Lighting.OutdoorAmbient = Color3.fromRGB(100, 90, 150)
	Lighting.EnvironmentDiffuseScale = 0.4
	local sky = Instance.new("Sky")
	sky.StarCount = 5000
	sky.MoonAngularSize = 0
	sky.SunAngularSize = 0
	sky.CelestialBodiesShown = false
	sky.Parent = Lighting
	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.25
	atmo.Color = Color3.fromRGB(80, 50, 140)
	atmo.Decay = Color3.fromRGB(30, 10, 60)
	atmo.Glare = 0.2
	atmo.Haze = 1.5
	atmo.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.8
	bloom.Size = 30
	bloom.Threshold = 0.9
	bloom.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.15
	cc.Contrast = 0.1
	cc.Parent = Lighting
end

local function buildHub(parent: Instance)
	local ground = part({
		Name = "Ground",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(4, 360, 360),
		CFrame = CFrame.new(0, -2, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Slate,
		Color = Color3.fromRGB(35, 30, 55),
	})
	ground.Parent = parent

	local hub = part({
		Name = "HubPad",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1, 50, 50),
		CFrame = CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(110, 60, 220),
	})
	hub.Parent = parent

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(0, 1.2, 0)
	spawn.Transparency = 1
	spawn.CanCollide = true
	spawn.Neutral = true
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	spawn.Parent = parent

	-- Central floating "mother meteor" landmark
	local core = part({
		Name = "MotherMeteor",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(22, 22, 22),
		CFrame = CFrame.new(0, 40, 0),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(255, 120, 40),
		CanCollide = false,
		CastShadow = false,
	})
	local light = Instance.new("PointLight")
	light.Range = 60
	light.Brightness = 3
	light.Color = Color3.fromRGB(255, 150, 80)
	light.Parent = core
	local fire = Instance.new("Fire")
	fire.Size = 25
	fire.Heat = 15
	fire.Parent = core
	core.Parent = parent

	-- Floating rocks for ambience
	local rng = Random.new(42)
	for i = 1, 40 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local radius = rng:NextNumber(190, 320)
		local s = rng:NextNumber(4, 16)
		local rock = part({
			Name = "Asteroid",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(s, s * rng:NextNumber(0.6, 1), s),
			CFrame = CFrame.new(math.cos(angle) * radius, rng:NextNumber(20, 120), math.sin(angle) * radius),
			Material = Enum.Material.Slate,
			Color = Color3.fromRGB(70, 60, 90),
			CanCollide = false,
		})
		rock.Parent = parent
	end
end

local function slotLayout(origin: CFrame): { Vector3 }
	local positions = {}
	local maxSlots = Config.BASE_SLOTS + Config.MAX_BOUGHT_SLOTS + Config.PASS_EXTRA_SLOTS
	local cols = Config.SLOT_COLUMNS
	local rows = math.ceil(maxSlots / cols)
	for i = 1, maxSlots do
		local c = (i - 1) % cols
		local r = math.floor((i - 1) / cols)
		local x = (c - (cols - 1) / 2) * Config.SLOT_SPACING
		local z = (r - (rows - 1) / 2) * Config.SLOT_SPACING
		positions[i] = (origin * CFrame.new(x, 0, z)).Position
	end
	return positions
end

local function buildPlot(index: number, parent: Instance): Plot
	local angle = (index - 1) / World.PLOT_COUNT * math.pi * 2
	local pos = Vector3.new(math.cos(angle) * World.RING_RADIUS, 0, math.sin(angle) * World.RING_RADIUS)
	-- Face the hub
	local origin = CFrame.lookAt(pos, Vector3.new(0, 0, 0)) * CFrame.Angles(0, math.pi, 0)
	origin = origin + Vector3.new(0, 1, 0)

	local model = Instance.new("Model")
	model.Name = "Plot" .. index

	local cols = Config.SLOT_COLUMNS
	local maxSlots = Config.BASE_SLOTS + Config.MAX_BOUGHT_SLOTS + Config.PASS_EXTRA_SLOTS
	local rows = math.ceil(maxSlots / cols)
	local w = cols * Config.SLOT_SPACING + 6
	local d = rows * Config.SLOT_SPACING + 6

	local base = part({
		Name = "Base",
		Size = Vector3.new(w, 1, d),
		CFrame = origin,
		Material = Enum.Material.Slate,
		Color = Color3.fromRGB(38, 30, 66),
	})
	base.Parent = model

	-- Corner decorations: Kenney CC0 crystal clusters when available, procedural spikes otherwise
	local crng = Random.new(index * 31)
	local plotColor = Color3.fromHSV((index - 1) / World.PLOT_COUNT, 0.55, 1)
	local function deco(name: string, size: number, cf: CFrame, color: Color3, material: Enum.Material): boolean
		local parts = ModelLibrary.parts(name, size, cf, color, material)
		if not parts then
			return false
		end
		for _, p in parts do
			p.Parent = model
		end
		return true
	end
	local usedMeshes = false
	for ci, corner in { Vector3.new(1, 0, 1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, -1) } do
		local cf = origin * CFrame.new(corner.X * (w / 2 - 2.5), 2.5, corner.Z * (d / 2 - 2.5)) * CFrame.Angles(0, ci * 1.3, 0)
		if deco(if ci % 2 == 0 then "rock_crystalsLargeA" else "rock_crystalsLargeB", 7, cf, plotColor, Enum.Material.Glass) then
			usedMeshes = true
		end
	end
	if usedMeshes then
		deco("satelliteDish_large", 11, origin * CFrame.new(-w / 2 - 6, 5, -d / 2 + 6) * CFrame.Angles(0, math.rad(200), 0), Color3.fromRGB(200, 200, 215), Enum.Material.Metal)
		deco("rover", 6, origin * CFrame.new(w / 2 + 5, 2.5, d / 2 - 4) * CFrame.Angles(0, math.rad(-120), 0), Color3.fromRGB(230, 230, 240), Enum.Material.SmoothPlastic)
		deco("astronautA", 4, origin * CFrame.new(w / 2 + 6, 2.5, d / 2 + 2) * CFrame.Angles(0, math.rad(-150), 0), Color3.fromRGB(245, 245, 255), Enum.Material.SmoothPlastic)
	end
	for _, corner in if usedMeshes then {} else { Vector3.new(1, 0, 1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, -1) } do
		for k = 1, 3 do
			local h = crng:NextNumber(4, 9)
			local crystal = part({
				Name = "Crystal",
				Size = Vector3.new(1.4, h, 1.4),
				CFrame = origin
					* CFrame.new(corner.X * (w / 2 - 2) + crng:NextNumber(-1.2, 1.2), h / 2, corner.Z * (d / 2 - 2) + crng:NextNumber(-1.2, 1.2))
					* CFrame.Angles(crng:NextNumber(-0.35, 0.35), crng:NextNumber(0, 3), crng:NextNumber(-0.35, 0.35)),
				Material = Enum.Material.Glass,
				Transparency = 0.15,
				Color = Color3.fromHSV((index - 1) / World.PLOT_COUNT + k * 0.04, 0.6, 1),
				CanCollide = false,
			})
			crystal.Parent = model
		end
	end

	-- Neon border
	local borderColor = Color3.fromHSV((index - 1) / World.PLOT_COUNT, 0.7, 1)
	for _, spec in
		{
			{ Vector3.new(w + 1, 1.2, 1), CFrame.new(0, 0.2, d / 2) },
			{ Vector3.new(w + 1, 1.2, 1), CFrame.new(0, 0.2, -d / 2) },
			{ Vector3.new(1, 1.2, d + 1), CFrame.new(w / 2, 0.2, 0) },
			{ Vector3.new(1, 1.2, d + 1), CFrame.new(-w / 2, 0.2, 0) },
		}
	do
		local b = part({
			Name = "Border",
			Size = spec[1],
			CFrame = origin * spec[2],
			Material = Enum.Material.Neon,
			Color = borderColor,
		})
		b.Parent = model
	end

	-- Bridge to hub
	local bridgeStart = origin * CFrame.new(0, 0, d / 2)
	local hubEdge = Vector3.new(0, 1, 0) + (pos.Unit * 25)
	local mid = (bridgeStart.Position + hubEdge) / 2
	local len = (bridgeStart.Position - hubEdge).Magnitude
	local bridge = part({
		Name = "Bridge",
		Size = Vector3.new(10, 1, len),
		CFrame = CFrame.lookAt(mid, hubEdge),
		Material = Enum.Material.Glass,
		Transparency = 0.3,
		Color = borderColor,
	})
	bridge.Parent = model

	local positions = slotLayout(origin * CFrame.new(0, 0.55, 0))
	local pads = {}
	for i, p in positions do
		local pad = part({
			Name = "Slot" .. i,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.25, 6, 6),
			CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.rad(90)),
			Material = Enum.Material.Neon,
			Color = Color3.fromRGB(60, 55, 90),
			Transparency = 0.6,
			CanCollide = false,
		})
		pad.Parent = model
		local inner = part({
			Name = "SlotInner",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.3, 5, 5),
			CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.rad(90)),
			Material = Enum.Material.SmoothPlastic,
			Color = Color3.fromRGB(22, 16, 40),
			CanCollide = false,
		})
		inner.Parent = model
		pads[i] = pad
	end

	-- Owner sign
	local signPart = part({
		Name = "Sign",
		Size = Vector3.new(16, 6, 1),
		CFrame = origin * CFrame.new(0, 8, -d / 2 - 1) * CFrame.Angles(0, math.pi, 0),
		Material = Enum.Material.Neon,
		Color = borderColor,
		Transparency = 0.2,
		CanCollide = false,
	})
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(20, 15, 35)
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.Text = "Empty Plot"
	label.Parent = gui
	gui.Parent = signPart
	signPart.Parent = model

	model.Parent = parent
	return {
		index = index,
		model = model,
		origin = origin,
		slotPositions = positions,
		slotPads = pads,
		sign = label,
		owner = nil,
	}
end

function World.build()
	buildLighting()
	local folder = Instance.new("Folder")
	folder.Name = "Map"
	folder.Parent = Workspace
	buildHub(folder)
	local plotFolder = Instance.new("Folder")
	plotFolder.Name = "Plots"
	plotFolder.Parent = Workspace
	for i = 1, World.PLOT_COUNT do
		plots[i] = buildPlot(i, plotFolder)
	end
	local meteorFolder = Instance.new("Folder")
	meteorFolder.Name = "Meteors"
	meteorFolder.Parent = Workspace
end

function World.claim(player: Player): Plot?
	for _, plot in plots do
		if plot.owner == nil then
			plot.owner = player
			plot.sign.Text = player.DisplayName .. "'s Meteors"
			return plot
		end
	end
	return nil
end

function World.release(plot: Plot)
	plot.owner = nil
	plot.sign.Text = "Empty Plot"
end

function World.plots(): { Plot }
	return plots
end

return World
