local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local flySpeed = 60          -- Change this to make it faster/slower

-- True while Space, gamepad A or the mobile jump button is held
local function isFlyHeld(humanoid)
	if UserInputService:GetFocusedTextBox() then
		return false -- typing in chat
	end
	return UserInputService:IsKeyDown(Enum.KeyCode.Space)
		or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA)
		or humanoid.Jump -- mobile jump button
end

-- The character is looked up every frame, so this keeps working after respawn
RunService.RenderStepped:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart or humanoid.Health <= 0 then return end

	if isFlyHeld(humanoid) then
		-- Leave the ground state first, or the floor holds the character down
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		local velocity = rootPart.AssemblyLinearVelocity
		rootPart.AssemblyLinearVelocity = Vector3.new(velocity.X, flySpeed, velocity.Z)
	end
end)
