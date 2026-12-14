--!strict
-- First-merge guide: until the player has merged once, two of their meteors with the same tier
-- blink with a highlight so it is obvious what to tap. EXP-002.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local StateRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("State") :: RemoteEvent

local merges = -1
StateRemote.OnClientEvent:Connect(function(st)
	merges = st.merges or merges
end)

local current: { Highlight } = {}
local function clear()
	for _, h in current do
		h:Destroy()
	end
	current = {}
end

local function findPair(): (Model?, Model?)
	local byTier: { [number]: Model } = {}
	for _, inst in CollectionService:GetTagged("Meteor") do
		if inst:IsA("Model") and inst:GetAttribute("Owner") == player.UserId then
			local t = inst:GetAttribute("Tier")
			if type(t) == "number" then
				if byTier[t] then
					return byTier[t], inst
				end
				byTier[t] = inst
			end
		end
	end
	return nil, nil
end

task.spawn(function()
	local on = false
	while true do
		task.wait(0.5)
		if merges ~= 0 then
			clear()
			if merges > 0 then
				break
			end
			continue
		end
		local a, b = findPair()
		clear()
		on = not on
		if a and b and on then
			for _, m in { a, b } do
				if not m:FindFirstChild("Select") then
					local h = Instance.new("Highlight")
					h.Name = "TutorialGlow"
					h.FillColor = Color3.fromRGB(120, 255, 160)
					h.OutlineColor = Color3.fromRGB(255, 255, 255)
					h.FillTransparency = 0.4
					h.Parent = m
					table.insert(current, h)
				end
			end
		end
	end
	clear()
end)
