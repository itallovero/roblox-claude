-- Open Cloud Luau Execution smoke test: loads the real server module inside a Roblox server.
local out = {}
local function check(name, ok, detail)
	table.insert(out, (ok and "PASS " or "FAIL ") .. name .. (detail and (" (" .. tostring(detail) .. ")") or ""))
end
local ok, Game = pcall(require, game.ServerScriptService.Server.Game)
check("require Game", ok, if ok then nil else Game)
if ok then
	check("8 plots", #workspace.Plots:GetChildren() == 8, #workspace.Plots:GetChildren())
	check("remotes", game.ReplicatedStorage.Remotes:FindFirstChild("Action") ~= nil)
	check("map built", workspace.Map:FindFirstChild("MotherMeteor") ~= nil)
	check("leaderboard", workspace.Map:FindFirstChild("Leaderboard") ~= nil)
	check("gift action", Game.Actions.claimGift ~= nil)
	check("quest action", Game.Actions.claimQuest ~= nil)
	local Stats = require(game.ServerScriptService.Server.Stats)
	check("stats add", pcall(Stats.add, "merges", 1))
	local Visuals = require(game.ServerScriptService.Server.MeteorVisuals)
	local vok, err = pcall(function()
		for t = 1, 35 do
			local p = Visuals.create(t, Vector3.new(t * 8, 0, 0), workspace.Meteors, t % 2 == 0)
			Visuals.setSelected(p, true)
			Visuals.setSelected(p, false)
		end
		Visuals.burst(Vector3.zero, Color3.new(1, 0, 0), true)
	end)
	check("meteor visuals all tiers", vok, err)
	local plot = Game.World.claim({ DisplayName = "Tester" } :: any)
	check("kenney meshes loaded", require(game.ServerScriptService.Server.ModelLibrary).has("meteor_detailed"))
	check("plot claim", plot ~= nil and #plot.slotPositions == 30, plot and #plot.slotPositions)
	local bok, berr = pcall(function()
		for t = 1, 35 do
			local m = Visuals.build(t, CFrame.new(0, 50, t * 10), 2.4)
			assert(m.PrimaryPart, "no primary " .. t)
			m.Parent = workspace
		end
	end)
	check("trophy build all tiers", bok, berr)
end
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.Config)
check("tiers", #Config.TIERS == 35)
for k, v in Config.GamePasses do check("pass id " .. k, v.id > 0) end
for k, v in Config.Products do check("product id " .. k, v.id > 0) end
return table.concat(out, "\n")
