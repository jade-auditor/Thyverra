--============================================================
-- QYRAETH
-- THYVERRA
-- Developer Flight Controller
--============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------

local NORMAL_SPEED = 70
local FAST_SPEED = 200

local TOGGLE_KEY = Enum.KeyCode.F

------------------------------------------------------------
-- STATE
------------------------------------------------------------

local flying = false

local forward = false
local backward = false
local left = false
local right = false
local up = false
local down = false
local fast = false

local character
local humanoid
local rootPart

local attachment
local linearVelocity
local alignOrientation

------------------------------------------------------------
-- CHARACTER SETUP
------------------------------------------------------------

local function setupCharacter(newCharacter)

	character = newCharacter

	humanoid = character:WaitForChild("Humanoid")
	rootPart = character:WaitForChild("HumanoidRootPart")

end

if player.Character then
	setupCharacter(player.Character)
end

player.CharacterAdded:Connect(function(newCharacter)

	-- Make sure flight objects from the previous
	-- character don't survive a respawn.

	flying = false

	attachment = nil
	linearVelocity = nil
	alignOrientation = nil

	setupCharacter(newCharacter)

end)

------------------------------------------------------------
-- START FLIGHT
------------------------------------------------------------

local function startFlight()

	if flying then
		return
	end

	if not rootPart or not humanoid then
		warn("Flight failed: character not ready.")
		return
	end

	flying = true

	--------------------------------------------------------
	-- Attachment
	--------------------------------------------------------

	attachment = Instance.new("Attachment")

	attachment.Name = "ThyverraFlightAttachment"

	attachment.Parent = rootPart

	--------------------------------------------------------
	-- Linear velocity
	--------------------------------------------------------

	linearVelocity = Instance.new("LinearVelocity")

	linearVelocity.Name = "ThyverraFlightVelocity"

	linearVelocity.Attachment0 = attachment

	linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World

	linearVelocity.MaxForce = math.huge

	linearVelocity.VectorVelocity = Vector3.zero

	linearVelocity.Parent = rootPart

	--------------------------------------------------------
	-- Orientation
	--------------------------------------------------------

	alignOrientation = Instance.new("AlignOrientation")

	alignOrientation.Name = "ThyverraFlightOrientation"

	alignOrientation.Attachment0 = attachment

	alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment

	alignOrientation.RigidityEnabled = false

	alignOrientation.MaxTorque = math.huge

	alignOrientation.Responsiveness = 25

	alignOrientation.Parent = rootPart

	--------------------------------------------------------
	-- Disable normal humanoid movement
	--------------------------------------------------------

	humanoid.AutoRotate = false

	print("THYVERRA FLIGHT: ENABLED")

end

------------------------------------------------------------
-- STOP FLIGHT
------------------------------------------------------------

local function stopFlight()

	if not flying then
		return
	end

	flying = false

	--------------------------------------------------------
	-- Remove physics controllers
	--------------------------------------------------------

	if linearVelocity then
		linearVelocity:Destroy()
		linearVelocity = nil
	end

	if alignOrientation then
		alignOrientation:Destroy()
		alignOrientation = nil
	end

	if attachment then
		attachment:Destroy()
		attachment = nil
	end

	--------------------------------------------------------
	-- Restore humanoid
	--------------------------------------------------------

	if humanoid then
		humanoid.AutoRotate = true
	end

	print("THYVERRA FLIGHT: DISABLED")

end

------------------------------------------------------------
-- TOGGLE FLIGHT
------------------------------------------------------------

local function toggleFlight()

	if flying then
		stopFlight()
	else
		startFlight()
	end

end

------------------------------------------------------------
-- KEYBOARD INPUT
------------------------------------------------------------

UserInputService.InputBegan:Connect(function(input, processed)

	if processed then
		return
	end

	local key = input.KeyCode

	--------------------------------------------------------
	-- Toggle
	--------------------------------------------------------

	if key == TOGGLE_KEY then

		toggleFlight()

		return

	end

	--------------------------------------------------------
	-- Movement
	--------------------------------------------------------

	if key == Enum.KeyCode.W then
		forward = true

	elseif key == Enum.KeyCode.S then
		backward = true

	elseif key == Enum.KeyCode.A then
		left = true

	elseif key == Enum.KeyCode.D then
		right = true

	elseif key == Enum.KeyCode.Space then
		up = true

	elseif key == Enum.KeyCode.LeftControl then
		down = true

	elseif key == Enum.KeyCode.LeftShift then
		fast = true

	end

end)

------------------------------------------------------------
-- KEY RELEASE
------------------------------------------------------------

UserInputService.InputEnded:Connect(function(input)

	local key = input.KeyCode

	if key == Enum.KeyCode.W then
		forward = false

	elseif key == Enum.KeyCode.S then
		backward = false

	elseif key == Enum.KeyCode.A then
		left = false

	elseif key == Enum.KeyCode.D then
		right = false

	elseif key == Enum.KeyCode.Space then
		up = false

	elseif key == Enum.KeyCode.LeftControl then
		down = false

	elseif key == Enum.KeyCode.LeftShift then
		fast = false

	end

end)

------------------------------------------------------------
-- FLIGHT UPDATE
------------------------------------------------------------

RunService.RenderStepped:Connect(function()

	if not flying then
		return
	end

	if not rootPart or not rootPart.Parent then
		return
	end

	if not linearVelocity or not alignOrientation then
		return
	end

	--------------------------------------------------------
	-- Camera
	--------------------------------------------------------

	camera = workspace.CurrentCamera

	if not camera then
		return
	end

	local cameraCFrame = camera.CFrame

	local cameraForward = cameraCFrame.LookVector
	local cameraRight = cameraCFrame.RightVector

	--------------------------------------------------------
	-- Movement
	--------------------------------------------------------

	local movement = Vector3.zero

	if forward then
		movement += cameraForward
	end

	if backward then
		movement -= cameraForward
	end

	if right then
		movement += cameraRight
	end

	if left then
		movement -= cameraRight
	end

	if up then
		movement += Vector3.yAxis
	end

	if down then
		movement -= Vector3.yAxis
	end

	--------------------------------------------------------
	-- Normalize
	--------------------------------------------------------

	if movement.Magnitude > 0 then
		movement = movement.Unit
	end

	--------------------------------------------------------
	-- Speed
	--------------------------------------------------------

	local speed = NORMAL_SPEED

	if fast then
		speed = FAST_SPEED
	end

	--------------------------------------------------------
	-- Apply velocity
	--------------------------------------------------------

	linearVelocity.VectorVelocity =
		movement * speed

	--------------------------------------------------------
	-- Face camera direction
	--------------------------------------------------------

	alignOrientation.CFrame =
		CFrame.lookAt(
			Vector3.zero,
			cameraForward
		)

end)