local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local enabled = false
local targetSpeed = 500
local appliedSpeed = 0
local speedTransition = 0.15
local accelLimit = 700
local seat
local rootPart

local function getSeat()
	if hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
		return hum.SeatPart
	end
end

local function getCarRoot(seat)
	local model = seat.Parent
	if model:IsA("Model") then
		return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not enabled or not seat or not rootPart then return end

	local currentVel = rootPart.AssemblyLinearVelocity
	local forward = rootPart.CFrame.LookVector
	local currentSpeed = forward:Dot(Vector3.new(currentVel.X, 0, currentVel.Z))

	local diff = targetSpeed - appliedSpeed
	local step = math.clamp(diff, -accelLimit * dt, accelLimit * dt)
	appliedSpeed += step * speedTransition

	local speedDiff = appliedSpeed - currentSpeed
	local velocityChange = forward * speedDiff

	local force = velocityChange * rootPart.AssemblyMass / dt
	local maxForce = rootPart.AssemblyMass * 500
	if force.Magnitude > maxForce then
		force = force.Unit * maxForce
	end

	local impulse = force * dt
	rootPart:ApplyImpulse(impulse)

	local rightVector = rootPart.CFrame.RightVector
	local lateralVel = rightVector * rightVector:Dot(currentVel)
	local dampingFactor = 0.92
	local lateralDamping = lateralVel * (1 - dampingFactor)
	rootPart:ApplyImpulse(-lateralDamping * rootPart.AssemblyMass * dt)

	if rootPart.AssemblyAngularVelocity.Magnitude > 0.05 then
		local angularDamping = rootPart.AssemblyAngularVelocity * 0.85
		rootPart.AssemblyAngularVelocity =
			rootPart.AssemblyAngularVelocity - (angularDamping * dt * 20)
	end
end)

local gui = Instance.new("ScreenGui", player.PlayerGui)
gui.ResetOnSpawn = false

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(180,150)
frame.Position = UDim2.fromScale(0.5,0.15)
frame.AnchorPoint = Vector2.new(0.5,0)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,10)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,25)
title.BackgroundColor3 = Color3.fromRGB(20,20,20)
title.Text = "Zebonize HUB V.Private"
title.Font = Enum.Font.GothamBold
title.TextSize = 14
Instance.new("UICorner", title).CornerRadius = UDim.new(0,10)

task.spawn(function()
	local h = 0
	while title.Parent do
		h = (h + 0.025) % 1
		title.TextColor3 = Color3.fromHSV(h,1,1)
		task.wait(0.1)
	end
end)

local toggle = Instance.new("TextButton", frame)
toggle.Size = UDim2.new(1,-20,0,30)
toggle.Position = UDim2.fromOffset(10,35)
toggle.Text = "START"
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 14
toggle.BackgroundColor3 = Color3.fromRGB(200,50,50)
toggle.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0,7)

local box = Instance.new("TextBox", frame)
box.Size = UDim2.new(1,-20,0,30)
box.Position = UDim2.fromOffset(10,75)
box.Text = tostring(targetSpeed)
box.Font = Enum.Font.GothamBold
box.TextSize = 14
box.BackgroundColor3 = Color3.fromRGB(30,30,30)
box.TextColor3 = Color3.fromRGB(0,255,255)
box.ClearTextOnFocus = false
Instance.new("UICorner", box).CornerRadius = UDim.new(0,7)

toggle.MouseButton1Click:Connect(function()
	enabled = not enabled
	if enabled then
		seat = getSeat()
		if seat then
			rootPart = getCarRoot(seat)
			if rootPart then
				local currentVel = rootPart.AssemblyLinearVelocity
				appliedSpeed = Vector3.new(
					currentVel.X,
					0,
					currentVel.Z
				).Magnitude
				toggle.Text = "STOP (" .. targetSpeed .. ")"
				toggle.BackgroundColor3 = Color3.fromRGB(50,200,50)
			else
				enabled = false
				toggle.Text = "START"
				toggle.BackgroundColor3 = Color3.fromRGB(200,50,50)
			end
		else
			enabled = false
			toggle.Text = "START"
			toggle.BackgroundColor3 = Color3.fromRGB(200,50,50)
		end
	else
		toggle.Text = "START"
		toggle.BackgroundColor3 = Color3.fromRGB(200,50,50)
	end
end)

box.FocusLost:Connect(function()
	local v = tonumber(box.Text)
	if v and v >= 100 and v <= 5000 then
		targetSpeed = math.floor(v)
	end
	box.Text = tostring(targetSpeed)
	if enabled then
		toggle.Text = "STOP (" .. targetSpeed .. ")"
	end
end)

hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
	seat = getSeat()
	if seat then
		rootPart = getCarRoot(seat)
	end
end)

hum.Died:Connect(function()
	enabled = false
	toggle.Text = "START"
	toggle.BackgroundColor3 = Color3.fromRGB(200,50,50)
end)

player.CharacterAdded:Connect(function(newChar)
	char = newChar
	hum = newChar:WaitForChild("Humanoid")
	enabled = false
	appliedSpeed = 0
end)
