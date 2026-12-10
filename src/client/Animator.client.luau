--!strict
-- Client-side juice: meteors drop in, spin and bob; trophies rotate slowly.
-- Purely local (server never moves meteors after spawning), so no replication conflicts.
-- Original work, EXP-002.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

type Entry = { model: Model, base: CFrame, born: number, phase: number, speed: number, drop: boolean }
local entries: { [Model]: Entry } = {}

local DROP_TIME = 0.45
local DROP_HEIGHT = 28

local function track(inst: Instance, spin: number)
	if not inst:IsA("Model") then
		return
	end
	local model = inst :: Model
	local function start()
		if not model.PrimaryPart then
			return
		end
		entries[model] = {
			model = model,
			base = model:GetPivot(),
			born = os.clock(),
			phase = math.random() * math.pi * 2,
			speed = spin * (0.7 + math.random() * 0.6),
			drop = model:GetAttribute("Drop") == true,
		}
	end
	if model.PrimaryPart then
		start()
	else
		task.delay(0.2, start)
	end
end

local function untrack(inst: Instance)
	entries[inst :: Model] = nil
end

for _, m in CollectionService:GetTagged("Meteor") do
	track(m, 0.8)
end
for _, m in CollectionService:GetTagged("Trophy") do
	track(m, 0.35)
end
CollectionService:GetInstanceAddedSignal("Meteor"):Connect(function(m)
	track(m, 0.8)
end)
CollectionService:GetInstanceAddedSignal("Trophy"):Connect(function(m)
	track(m, 0.35)
end)
CollectionService:GetInstanceRemovedSignal("Meteor"):Connect(untrack)
CollectionService:GetInstanceRemovedSignal("Trophy"):Connect(untrack)

RunService.RenderStepped:Connect(function()
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local camPos = cam.CFrame.Position
	local now = os.clock()
	for model, e in entries do
		if not model.Parent then
			entries[model] = nil
			continue
		end
		local age = now - e.born
		local pos = e.base.Position
		if (pos - camPos).Magnitude > 120 and age > DROP_TIME then
			continue
		end
		local offset = Vector3.new(0, math.sin(now * 2 + e.phase) * 0.25, 0)
		if e.drop and age < DROP_TIME then
			local t = age / DROP_TIME
			offset += Vector3.new(0, DROP_HEIGHT * (1 - t * t), 0)
		end
		local rot = CFrame.Angles(0.15 * math.sin(now + e.phase), now * e.speed + e.phase, 0)
		model:PivotTo(CFrame.new(pos + offset) * rot)
	end
end)
