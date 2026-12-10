--!strict
-- Builds meteor parts procedurally (no external meshes/textures). Original work, EXP-002.

local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Economy = require(Shared.Economy)

local MeteorVisuals = {}

function MeteorVisuals.size(tier: number): number
	return math.min(6.2, 2 + tier * 0.13)
end

function MeteorVisuals.create(tier: number, position: Vector3, parent: Instance, animate: boolean): BasePart
	local info = Config.TIERS[tier] or Config.TIERS[#Config.TIERS]
	local s = MeteorVisuals.size(tier)
	local p = Instance.new("Part")
	p.Name = "Meteor_T" .. tier
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(s, s, s)
	p.Anchored = true
	p.CanCollide = false
	p.CastShadow = tier < 10
	p.Color = info.color
	if tier <= 3 then
		p.Material = Enum.Material.Slate
	elseif tier <= 9 then
		p.Material = Enum.Material.Basalt
	elseif tier % 2 == 0 then
		p.Material = Enum.Material.Neon
	else
		p.Material = Enum.Material.Glass
	end
	p:SetAttribute("Tier", tier)
	local target = position + Vector3.new(0, s / 2 + 0.6, 0)

	if tier >= 4 then
		local light = Instance.new("PointLight")
		light.Color = info.color
		light.Range = 6 + math.min(tier, 20) * 0.4
		light.Brightness = 1.5
		light.Parent = p
	end
	if tier >= 6 then
		local fx = Instance.new("ParticleEmitter")
		fx.Color = ColorSequence.new(info.color, Color3.new(1, 1, 1))
		fx.LightEmission = 1
		fx.Size = NumberSequence.new(s * 0.25, 0)
		fx.Lifetime = NumberRange.new(0.5, 1)
		fx.Rate = math.min(4 + tier, 25)
		fx.Speed = NumberRange.new(1, 3)
		fx.SpreadAngle = Vector2.new(180, 180)
		fx.Transparency = NumberSequence.new(0.2, 1)
		fx.Parent = p
	end
	if tier >= 15 then
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = info.color
		sparkles.Parent = p
	end

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(110, 34)
	bb.StudsOffset = Vector3.new(0, s / 2 + 1.2, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 60
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = string.format("%d · +%s/s", tier, Economy.format(Economy.incomeOfTier(tier)))
	label.Parent = bb
	bb.Parent = p

	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 90
	click.Parent = p

	CollectionService:AddTag(p, "Meteor")

	if animate then
		p.CFrame = CFrame.new(target + Vector3.new(0, 30, 0))
		p.Parent = parent
		TweenService:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = CFrame.new(target) }):Play()
	else
		p.CFrame = CFrame.new(target)
		p.Parent = parent
	end
	return p
end

function MeteorVisuals.burst(position: Vector3, color: Color3, big: boolean)
	local e = Instance.new("Explosion")
	e.BlastPressure = 0
	e.BlastRadius = 0
	e.DestroyJointRadiusPercent = 0
	e.Position = position
	e.Visible = big
	e.Parent = workspace
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = position
	local fx = Instance.new("ParticleEmitter")
	fx.Color = ColorSequence.new(color)
	fx.LightEmission = 1
	fx.Size = NumberSequence.new(1.2, 0)
	fx.Speed = NumberRange.new(12, 22)
	fx.Lifetime = NumberRange.new(0.4, 0.8)
	fx.SpreadAngle = Vector2.new(180, 180)
	fx.Rate = 0
	fx.Parent = anchor
	anchor.Parent = workspace
	fx:Emit(if big then 60 else 25)
	task.delay(1.5, function()
		anchor:Destroy()
	end)
end

function MeteorVisuals.setSelected(p: BasePart, selected: boolean)
	local h = p:FindFirstChild("Select")
	if selected and not h then
		local hl = Instance.new("Highlight")
		hl.Name = "Select"
		hl.FillTransparency = 0.6
		hl.FillColor = Color3.fromRGB(255, 255, 120)
		hl.OutlineColor = Color3.fromRGB(255, 255, 0)
		hl.Parent = p
	elseif not selected and h then
		h:Destroy()
	end
end

return MeteorVisuals
