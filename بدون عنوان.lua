local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local safeDistance = 18
local chaseMaxDistance = 120
local boostedSpeed = 28
local defaultSpeed = 16

-- فعّل أو عطّل الهولد (true = يثبّت مكانك ويوقف تحكم السكربت بالحركة)
local holdEnabled = false
local holdPosition = nil

local function setHold(state)
	holdEnabled = state
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if holdEnabled and root then
		holdPosition = root.CFrame
	else
		holdPosition = nil
	end
end

local function hasBomb(character)
	if not character then return false end
	if character:FindFirstChild("Bomb") then
		return true
	end
	local plr = Players:GetPlayerFromCharacter(character)
	if plr and plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("Bomb") then
		return true
	end
	return false
end

local function getNearestTargetRoot(myRoot)
	local nearestRoot = nil
	local shortestDist = chaseMaxDistance

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Character then
			local otherHum = other.Character:FindFirstChildOfClass("Humanoid")
			local otherRoot = other.Character:FindFirstChild("HumanoidRootPart")
			if otherRoot and otherHum and otherHum.Health > 0 then
				local dist = (myRoot.Position - otherRoot.Position).Magnitude
				if dist < shortestDist then
					shortestDist = dist
					nearestRoot = otherRoot
				end
			end
		end
	end

	return nearestRoot
end

RunService.Heartbeat:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then
