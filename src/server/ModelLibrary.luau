--!strict
-- Loads the Kenney Space Kit (CC0) meshes uploaded to the project owner's inventory
-- (ids in Shared/ModelAssets) once per server and hands out scaled, recolored clones.
-- Falls back to nil so callers can use procedural shapes. EXP-002.

local InsertService = game:GetService("InsertService")

local ModelAssets = require(game:GetService("ReplicatedStorage").Shared.ModelAssets)

local ModelLibrary = {}

local cache: { [string]: Model } = {}
local loaded = false

function ModelLibrary.preload()
	if loaded then
		return
	end
	loaded = true
	for name, id in ModelAssets :: any do
		local ok, m = pcall(InsertService.LoadAsset, InsertService, id)
		if ok and m then
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
					d.CanTouch = false
					d.CastShadow = false
				elseif d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
					d:Destroy() -- never run scripts from loaded assets
				end
			end
			cache[name] = m
		else
			warn("[ModelLibrary] failed to load", name, m)
		end
	end
end

function ModelLibrary.has(name: string): boolean
	return cache[name] ~= nil
end

-- Returns the parts of a clone scaled so its largest dimension equals `size`, pivoted at `cf`.
function ModelLibrary.parts(name: string, size: number, cf: CFrame, color: Color3?, material: Enum.Material?): { BasePart }?
	local src = cache[name]
	if not src then
		return nil
	end
	local clone = src:Clone()
	local ext = clone:GetExtentsSize()
	local maxDim = math.max(ext.X, ext.Y, ext.Z)
	if maxDim > 0 then
		clone:ScaleTo(clone:GetScale() * size / maxDim)
	end
	-- Center the bounding box on cf
	local boxCf = clone:GetBoundingBox()
	local offset = boxCf.Position - clone:GetPivot().Position
	clone:PivotTo(cf * CFrame.new(-offset))
	local list = {}
	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") then
			if color then
				d.Color = color
			end
			if material then
				d.Material = material
			end
			table.insert(list, d)
		end
	end
	return list
end

return ModelLibrary
