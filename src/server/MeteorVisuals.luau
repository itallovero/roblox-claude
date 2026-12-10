--!strict
-- Procedural meteor/planet/star models built only from engine primitives and built-in materials.
-- Each tier family has its own look: rocks with craters, ice, lava, metal, gems, ringed planets,
-- stars with coronas, galaxies, black holes with accretion discs. Original work, EXP-002.

local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local ModelLibrary = require(script.Parent.ModelLibrary)

local MeteorVisuals = {}

function MeteorVisuals.size(tier: number): number
	return math.min(5.6, 3 + tier * 0.08)
end

local function ball(model: Model, name: string, d: number, cf: CFrame, color: Color3, material: Enum.Material, transparency: number?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(d, d, d)
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Transparency = transparency or 0
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = true
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end

local function ring(model: Model, d: number, thickness: number, cf: CFrame, color: Color3, material: Enum.Material, transparency: number)
	local p = Instance.new("Part")
	p.Name = "Ring"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(thickness, d, d)
	p.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	p.Color = color
	p.Material = material
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = model
	return p
end

local function darker(c: Color3, f: number): Color3
	return Color3.new(c.R * f, c.G * f, c.B * f)
end

local function lighter(c: Color3, f: number): Color3
	return c:Lerp(Color3.new(1, 1, 1), f)
end

-- Kenney CC0 mesh for low tiers (rocks, crystals, meteors). Returns the core part or nil.
local MESH_BY_TIER: { [number]: { name: string, material: Enum.Material } } = {
	[1] = { name = "rocks_smallA", material = Enum.Material.Pebble },
	[2] = { name = "rock", material = Enum.Material.Rock },
	[3] = { name = "rock_largeA", material = Enum.Material.Rock },
	[4] = { name = "rock_crystals", material = Enum.Material.Ice },
	[5] = { name = "rock_crystalsLargeA", material = Enum.Material.Glacier },
	[6] = { name = "meteor", material = Enum.Material.CrackedLava },
	[7] = { name = "meteor_detailed", material = Enum.Material.CrackedLava },
	[8] = { name = "rock_largeB", material = Enum.Material.Foil },
	[9] = { name = "meteor_half", material = Enum.Material.DiamondPlate },
	[10] = { name = "meteor_detailed", material = Enum.Material.Foil },
}

local function meshCore(model: Model, tier: number, s: number, cf: CFrame, color: Color3): BasePart?
	local spec = MESH_BY_TIER[tier]
	if not spec then
		return nil
	end
	local parts = ModelLibrary.parts(spec.name, s * 1.15, cf, color, spec.material)
	if not parts or #parts == 0 then
		return nil
	end
	for i, p in parts do
		p.Name = if i == 1 then "Core" else "Detail"
		p.CanQuery = true
		if spec.material == Enum.Material.Foil then
			p.Reflectance = 0.2
		end
		p.Parent = model
	end
	return parts[1]
end

local function craters(model: Model, core: BasePart, color: Color3, count: number, rng: Random)
	local r = core.Size.X / 2
	for i = 1, count do
		local dir = rng:NextUnitVector()
		local cd = r * rng:NextNumber(0.3, 0.55)
		ball(model, "Crater", cd, core.CFrame * CFrame.new(dir * (r * 0.82)), darker(color, 0.55), Enum.Material.Slate)
	end
end

local function light(parent: Instance, color: Color3, range: number, brightness: number)
	-- Performance: real lights only on rare high tiers (Neon/ForceField already glow via bloom).
	local tier = (parent.Parent and parent.Parent:GetAttribute("Tier")) or 99
	if tier < 11 then
		return
	end
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Shadows = false
	l.Parent = parent
end

local function particles(parent: Instance, color: Color3, size: number, rate: number, speed: number)
	rate = math.max(2, rate * 0.4)
	local fx = Instance.new("ParticleEmitter")
	fx.Color = ColorSequence.new(color, lighter(color, 0.6))
	fx.LightEmission = 1
	fx.Size = NumberSequence.new(size, 0)
	fx.Lifetime = NumberRange.new(0.6, 1.2)
	fx.Rate = rate
	fx.Speed = NumberRange.new(speed * 0.5, speed)
	fx.SpreadAngle = Vector2.new(180, 180)
	fx.Transparency = NumberSequence.new(0.2, 1)
	fx.Parent = parent
end

-- Builds the visual for a tier at the origin CFrame `cf`, returning the model with PrimaryPart "Core".
function MeteorVisuals.build(tier: number, cf: CFrame, scale: number?): Model
	local info = Config.TIERS[tier] or Config.TIERS[#Config.TIERS]
	local color = info.color
	local s = MeteorVisuals.size(tier) * (scale or 1)
	local rng = Random.new(tier * 7919)
	local model = Instance.new("Model")
	model.Name = "Meteor_T" .. tier
	model:SetAttribute("Tier", tier)
	local core: BasePart
	local mesh = meshCore(model, tier, s, cf, color)

	if mesh then
		core = mesh
		if tier == 5 then
			particles(core, lighter(color, 0.4), s * 0.15, 6, 2)
		elseif tier == 7 then
			local fire = Instance.new("Fire")
			fire.Size = s * 1.4
			fire.Heat = 6
			fire.Color = color
			fire.SecondaryColor = Color3.fromRGB(255, 220, 80)
			fire.Parent = core
		elseif tier == 10 then
			local sp = Instance.new("Sparkles")
			sp.SparkleColor = color
			sp.Parent = core
		end
	elseif tier <= 3 then -- rocks
		core = ball(model, "Core", s, cf, color, if tier == 1 then Enum.Material.Pebble else Enum.Material.Rock)
		craters(model, core, color, 4 + tier, rng)
	elseif tier <= 5 then -- ice
		core = ball(model, "Core", s, cf, color, Enum.Material.Glacier)
		ball(model, "Frost", s * 1.12, cf, lighter(color, 0.5), Enum.Material.Ice, 0.6)
		light(core, color, 8, 1)
		if tier == 5 then
			particles(core, lighter(color, 0.4), s * 0.15, 6, 2)
		end
	elseif tier <= 7 then -- lava
		core = ball(model, "Core", s, cf, color, Enum.Material.CrackedLava)
		local fire = Instance.new("Fire")
		fire.Size = s * 1.4
		fire.Heat = 6
		fire.Color = color
		fire.SecondaryColor = Color3.fromRGB(255, 220, 80)
		fire.Parent = core
		light(core, color, 12, 2)
	elseif tier <= 10 then -- metals
		core = ball(model, "Core", s, cf, color, Enum.Material.Foil)
		core.Reflectance = 0.25
		craters(model, core, color, 5, rng)
		light(core, color, 10, 1.5)
		if tier == 10 then
			local sp = Instance.new("Sparkles")
			sp.SparkleColor = color
			sp.Parent = core
		end
	elseif tier <= 16 then -- gems / energy orbs
		core = ball(model, "Core", s, cf, color, Enum.Material.Glass, 0.25)
		ball(model, "Heart", s * 0.55, cf, lighter(color, 0.3), Enum.Material.Neon)
		light(core, color, 14, 2)
		particles(core, color, s * 0.12, 8, 3)
	elseif tier <= 20 then -- planets
		core = ball(model, "Core", s, cf, color, if tier == 18 then Enum.Material.CrackedLava else Enum.Material.Sand)
		ball(model, "Atmosphere", s * 1.12, cf, lighter(color, 0.5), Enum.Material.ForceField, 0.2)
		if tier >= 19 then
			ring(model, s * 1.9, 0.15, cf * CFrame.Angles(math.rad(20), 0, math.rad(10)), lighter(color, 0.3), Enum.Material.Neon, 0.35)
		end
		light(core, color, 14, 1.5)
	elseif tier <= 25 then -- stars
		core = ball(model, "Core", s, cf, color, Enum.Material.Neon)
		ball(model, "Corona", s * 1.35, cf, lighter(color, 0.2), Enum.Material.ForceField, 0)
		light(core, color, 20, 3)
		particles(core, color, s * 0.2, 14, 4)
		if tier == 25 then
			ring(model, s * 2.2, 0.1, cf * CFrame.Angles(math.rad(70), 0, 0), Color3.new(1, 1, 1), Enum.Material.Neon, 0.3)
		end
	elseif tier <= 30 then -- nebulae / galaxies
		core = ball(model, "Core", s * 0.7, cf, lighter(color, 0.4), Enum.Material.Neon)
		ball(model, "Cloud", s * 1.2, cf, color, Enum.Material.ForceField, 0)
		ring(model, s * 2.1, 0.12, cf * CFrame.Angles(math.rad(25), 0, 0), color, Enum.Material.Neon, 0.45)
		ring(model, s * 1.6, 0.12, cf * CFrame.Angles(math.rad(-30), math.rad(40), 0), lighter(color, 0.3), Enum.Material.Neon, 0.5)
		light(core, color, 22, 3)
		particles(core, color, s * 0.2, 18, 5)
	elseif tier <= 32 then -- void / black hole
		core = ball(model, "Core", s, cf, Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
		ring(model, s * 2.2, 0.2, cf * CFrame.Angles(math.rad(15), 0, 0), Color3.fromRGB(255, 140, 40), Enum.Material.Neon, 0.15)
		ring(model, s * 2.8, 0.1, cf * CFrame.Angles(math.rad(15), 0, 0), Color3.fromRGB(255, 80, 200), Enum.Material.Neon, 0.6)
		ball(model, "Lens", s * 1.25, cf, color, Enum.Material.ForceField, 0)
		light(core, Color3.fromRGB(255, 120, 60), 24, 3)
		particles(core, Color3.fromRGB(255, 140, 60), s * 0.15, 20, 2)
	else -- cosmic endgame
		core = ball(model, "Core", s, cf, color, Enum.Material.Neon)
		ball(model, "Aura", s * 1.4, cf, lighter(color, 0.3), Enum.Material.ForceField, 0)
		for k = 1, 3 do
			ring(model, s * (1.7 + k * 0.35), 0.1, cf * CFrame.Angles(math.rad(k * 55), math.rad(k * 30), 0), Color3.fromHSV(k / 3, 0.6, 1), Enum.Material.Neon, 0.35)
		end
		light(core, color, 26, 4)
		local sp = Instance.new("Sparkles")
		sp.SparkleColor = color
		sp.Parent = core
		particles(core, color, s * 0.25, 24, 6)
	end

	model.PrimaryPart = core
	model:SetAttribute("Tier", tier)
	return model
end

-- Creates an interactive board meteor resting on `position`.
function MeteorVisuals.create(tier: number, position: Vector3, parent: Instance, animate: boolean): Model
	local s = MeteorVisuals.size(tier)
	local model = MeteorVisuals.build(tier, CFrame.new(position + Vector3.new(0, s / 2 + 0.8, 0)))
	model:SetAttribute("Drop", animate)

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(34, 34)
	bb.StudsOffset = Vector3.new(0, s / 2 + 1.4, 0)
	bb.MaxDistance = 45
	bb.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.15
	label.BackgroundColor3 = Color3.fromRGB(25, 15, 50)
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.4
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = label
	local ring = Instance.new("UIStroke")
	ring.Color = (Config.TIERS[tier] or Config.TIERS[1]).color
	ring.Thickness = 2
	ring.Parent = label
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.RichText = true
	label.Text = tostring(tier)
	label.Parent = bb
	bb.Adornee = model.PrimaryPart
	bb.Parent = model

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 90
	click.Parent = model

	CollectionService:AddTag(model, "Meteor")
	model.Parent = parent
	return model
end

function MeteorVisuals.burst(position: Vector3, color: Color3, big: boolean)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = position
	local fx = Instance.new("ParticleEmitter")
	fx.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	fx.LightEmission = 1
	fx.Size = NumberSequence.new(1.4, 0)
	fx.Speed = NumberRange.new(14, 26)
	fx.Lifetime = NumberRange.new(0.4, 0.9)
	fx.SpreadAngle = Vector2.new(180, 180)
	fx.Rate = 0
	fx.Parent = anchor
	local shock = Instance.new("ParticleEmitter")
	shock.Color = ColorSequence.new(Color3.new(1, 1, 1))
	shock.LightEmission = 1
	shock.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, if big then 14 else 8) })
	shock.Transparency = NumberSequence.new(0.3, 1)
	shock.Lifetime = NumberRange.new(0.35)
	shock.Speed = NumberRange.new(0)
	shock.Rate = 0
	shock.Parent = anchor
	light(anchor, color, if big then 30 else 16, 5)
	anchor.Parent = workspace
	fx:Emit(if big then 70 else 30)
	shock:Emit(1)
	task.delay(1.2, function()
		anchor:Destroy()
	end)
end

function MeteorVisuals.setSelected(m: Instance?, selected: boolean)
	if not m then
		return
	end
	local h = m:FindFirstChild("Select")
	if selected and not h then
		local hl = Instance.new("Highlight")
		hl.Name = "Select"
		hl.FillTransparency = 0.55
		hl.FillColor = Color3.fromRGB(255, 255, 120)
		hl.OutlineColor = Color3.fromRGB(255, 255, 0)
		hl.Parent = m
	elseif not selected and h then
		h:Destroy()
	end
end

return MeteorVisuals
