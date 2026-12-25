-- Hold SPACE: Superman fly toward where the camera looks
-- Press N (or tap the button): no clip on/off

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local flySpeed = 80          -- Change this to make it faster/slower
local lift = 0.3             -- Upward tilt, so a level camera still takes off

local flying = false
local noclip = false
local changedParts = {}      -- parts whose collision no clip turned off

local function getCharacter()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and rootPart and humanoid.Health > 0 then
		return character, humanoid, rootPart
	end
end

local function isFlyHeld(humanoid)
	if UserInputService:GetFocusedTextBox() then
		return false -- typing in chat
	end
	return UserInputService:IsKeyDown(Enum.KeyCode.Space)
		or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA)
		or humanoid.Jump -- mobile jump button
end

local function stopFlying(humanoid, rootPart)
	flying = false
	humanoid.PlatformStand = false

	-- Stand upright again, facing the same way
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.01 then
		rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + flat)
	end
	rootPart.AssemblyAngularVelocity = Vector3.zero
	humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
end

RunService.RenderStepped:Connect(function()
	local _, humanoid, rootPart = getCharacter()
	if not humanoid then
		flying = false
		return
	end

	if isFlyHeld(humanoid) then
		flying = true
		humanoid.PlatformStand = true

		local direction = (workspace.CurrentCamera.CFrame.LookVector + Vector3.new(0, lift, 0)).Unit
		local position = rootPart.Position
		-- Lie flat, head first
		rootPart.CFrame = CFrame.lookAt(position, position + direction) * CFrame.Angles(-math.pi / 2, 0, 0)
		rootPart.AssemblyLinearVelocity = direction * flySpeed
		rootPart.AssemblyAngularVelocity = Vector3.zero
	elseif flying then
		stopFlying(humanoid, rootPart)
	end
end)

-- Stretch the arms forward (runs after animations, so it isn't overwritten)
RunService.Stepped:Connect(function()
	local character, humanoid = getCharacter()
	if not character then return end

	if flying then
		local r15 = humanoid.RigType == Enum.HumanoidRigType.R15
		local raise = r15 and CFrame.Angles(math.pi, 0, 0) or nil
		for _, joint in ipairs(character:GetDescendants()) do
			if joint:IsA("Motor6D") then
				if joint.Name == "RightShoulder" or joint.Name == "LeftShoulder" then
					joint.Transform = raise
				elseif joint.Name == "Right Shoulder" then
					joint.Transform = CFrame.Angles(0, 0, math.pi)
				elseif joint.Name == "Left Shoulder" then
					joint.Transform = CFrame.Angles(0, 0, -math.pi)
				end
			end
		end
	end

	-- No clip: the game turns collision back on, so turn it off every step
	if noclip then
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				changedParts[part] = true
				part.CanCollide = false
			end
		end
	end
end)

-- On-screen button (for mobile too)
local gui = Instance.new("ScreenGui")
gui.Name = "NoClipGui"
gui.ResetOnSpawn = false

local old = player:WaitForChild("PlayerGui"):FindFirstChild(gui.Name)
if old then old:Destroy() end

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(130, 36)
button.Position = UDim2.new(0, 12, 0.5, -18)
button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
button.TextColor3 = Color3.new(1, 1, 1)
button.TextSize = 16
button.Text = "No Clip: OFF"
button.Parent = gui
gui.Parent = player.PlayerGui

local function toggleNoclip()
	noclip = not noclip
	button.Text = noclip and "No Clip: ON" or "No Clip: OFF"
	if not noclip then
		for part in pairs(changedParts) do
			part.CanCollide = true
		end
		table.clear(changedParts)
	end
end

button.Activated:Connect(toggleNoclip)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.N then
		toggleNoclip()
	end
end)
