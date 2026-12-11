--!strict
-- Reports client script errors (message + script path only) so broken UI can be detected remotely.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ScriptContext = game:GetService("ScriptContext")

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local function scrub(text: string): string
	-- Never send player identity: strip name and display name.
	local out = string.gsub(text, player.Name, "<player>", nil)
	if player.DisplayName ~= "" then
		out = string.gsub(out, player.DisplayName, "<player>", nil)
	end
	return out
end

local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ClientError") :: RemoteEvent
local sent = 0
ScriptContext.Error:Connect(function(message, _trace, source)
	if sent >= 5 then
		return
	end
	sent += 1
	local where = if source then source:GetFullName() else "?"
	remote:FireServer(scrub(where .. ": " .. tostring(message)))
end)
