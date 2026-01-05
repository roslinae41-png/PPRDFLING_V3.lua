--====================================================
-- PPRD FLING V3 (FULL FINAL - DELTA ANDROID)
-- SYNT.T BODYANGULAR FLING VERSION
--====================================================

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- VARIABLES
local TargetedPlayer = nil
local ViewConnection = nil
local FlingConnection = nil
local SavedCFrame = nil
local flingSpin = nil

local ViewOn = false
local FlingOn = false

--====================================================
-- DRAG FUNCTION (ANDROID FRIENDLY)
--====================================================
local function Drag(gui)
	local dragging, startPos, startGuiPos

	gui.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			startPos = input.Position
			startGuiPos = gui.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	gui.InputChanged:Connect(function(input)
		if dragging and input.Position then
			gui.Position = UDim2.new(
				startGuiPos.X.Scale,
				startGuiPos.X.Offset + (input.Position.X - startPos.X),
				startGuiPos.Y.Scale,
				startGuiPos.Y.Offset + (input.Position.Y - startPos.Y)
			)
		end
	end)
end

--====================================================
-- GUI SETUP
--====================================================
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "PPRD_FLING_V3"

-- Floating Button
local ball = Instance.new("TextButton", gui)
ball.Size = UDim2.new(0,50,0,50)
ball.Position = UDim2.new(0.05,0,0.5,0)
ball.Text = "⚡"
ball.TextScaled = true
ball.BackgroundColor3 = Color3.fromRGB(255,0,0)
Drag(ball)

-- Main Frame
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,520,0,430)
main.Position = UDim2.new(0.15,0,0.15,0)
main.BackgroundColor3 = Color3.fromRGB(255,255,255)
main.Visible = true
Drag(main)

ball.MouseButton1Click:Connect(function()
	main.Visible = not main.Visible
end)

-- Title
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1,0,0,40)
title.Text = "PPRD FLING V3 - DELTA"
title.TextScaled = true
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(0,0,0)

--====================================================
-- MANUAL TARGET
--====================================================
local inputBox = Instance.new("TextBox", main)
inputBox.PlaceholderText = "Username target..."
inputBox.Position = UDim2.new(0,10,0,50)
inputBox.Size = UDim2.new(0,300,0,35)
inputBox.TextColor3 = Color3.new(0,0,0)

local setTargetBtn = Instance.new("TextButton", main)
setTargetBtn.Text = "SET"
setTargetBtn.Position = UDim2.new(0,320,0,50)
setTargetBtn.Size = UDim2.new(0,180,0,35)
setTargetBtn.BackgroundColor3 = Color3.fromRGB(255,0,0)

setTargetBtn.MouseButton1Click:Connect(function()
	for _, p in pairs(Players:GetPlayers()) do
		if p.Name:lower():find(inputBox.Text:lower()) then
			TargetedPlayer = p
			break
		end
	end
end)

--====================================================
-- AUTO TARGET LIST
--====================================================
local playerList = Instance.new("ScrollingFrame", main)
playerList.Position = UDim2.new(0,10,0,95)
playerList.Size = UDim2.new(0,230,0,320)
playerList.Visible = false
playerList.CanvasSize = UDim2.new(0,0,0,0)

local function RefreshList()
	playerList:ClearAllChildren()
	local y = 0

	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			local b = Instance.new("TextButton", playerList)
			b.Size = UDim2.new(1,-5,0,35)
			b.Position = UDim2.new(0,0,0,y)
			b.Text = p.Name
			b.BackgroundColor3 = Color3.fromRGB(255,0,0)

			b.MouseButton1Click:Connect(function()
				TargetedPlayer = p
				inputBox.Text = p.Name
				playerList.Visible = false
			end)

			y += 40
			playerList.CanvasSize = UDim2.new(0,0,0,y)
		end
	end
end

RefreshList()
Players.PlayerAdded:Connect(RefreshList)
Players.PlayerRemoving:Connect(RefreshList)

--====================================================
-- BUTTON MAKER
--====================================================
local function Btn(text,y)
	local b = Instance.new("TextButton", main)
	b.Text = text
	b.Position = UDim2.new(0,260,0,y)
	b.Size = UDim2.new(0,240,0,40)
	b.BackgroundColor3 = Color3.fromRGB(255,0,0)
	return b
end

local autoBtn = Btn("+",60)
autoBtn.Size = UDim2.new(0,40,0,40)
autoBtn.Position = UDim2.new(0,465,0,50)
autoBtn.TextScaled = true

autoBtn.MouseButton1Click:Connect(function()
	playerList.Visible = not playerList.Visible
end)

local viewBtn  = Btn("VIEW TARGET",110)
local tpBtn    = Btn("TELEPORT",160)
local flingBtn = Btn("FLING (SYNT)",210)
local stopBtn  = Btn("STOP / RESET",260)

--====================================================
-- VIEW TARGET
--====================================================
viewBtn.MouseButton1Click:Connect(function()
	if not TargetedPlayer or not TargetedPlayer.Character then return end
	ViewOn = not ViewOn

	if ViewOn then
		ViewConnection = RunService.RenderStepped:Connect(function()
			Camera.CameraSubject = TargetedPlayer.Character:FindFirstChildOfClass("Humanoid")
		end)
	else
		if ViewConnection then ViewConnection:Disconnect() end
		Camera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	end
end)

--====================================================
-- TELEPORT
--====================================================
tpBtn.MouseButton1Click:Connect(function()
	if TargetedPlayer and TargetedPlayer.Character then
		LocalPlayer.Character.HumanoidRootPart.CFrame =
			TargetedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
	end
end)

--====================================================
-- FLING (BODYANGULAR / SYNT.T METHOD)
--====================================================
flingBtn.MouseButton1Click:Connect(function()
	if not TargetedPlayer then return end
	if not LocalPlayer.Character or not TargetedPlayer.Character then return end

	FlingOn = not FlingOn

	local char = LocalPlayer.Character
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	local targetHRP = TargetedPlayer.Character:FindFirstChild("HumanoidRootPart")

	if not hrp or not hum or not targetHRP then return end

	if FlingOn then
		SavedCFrame = hrp.CFrame
		hum:ChangeState(Enum.HumanoidStateType.Physics)

		if flingSpin then flingSpin:Destroy() end
		flingSpin = Instance.new("BodyAngularVelocity")
		flingSpin.AngularVelocity = Vector3.new(0, 500000, 0)
		flingSpin.MaxTorque = Vector3.new(9e9,9e9,9e9)
		flingSpin.P = 100000
		flingSpin.Parent = hrp

		FlingConnection = RunService.Stepped:Connect(function()
			hrp.CFrame = targetHRP.CFrame * CFrame.new(0,0,-1.5)
		end)
	else
		if FlingConnection then FlingConnection:Disconnect() end
		if flingSpin then flingSpin:Destroy() flingSpin = nil end
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		hrp.CFrame = SavedCFrame
	end
end)

--====================================================
-- STOP / RESET
--====================================================
stopBtn.MouseButton1Click:Connect(function()
	if ViewConnection then ViewConnection:Disconnect() end
	if FlingConnection then FlingConnection:Disconnect() end
	if flingSpin then flingSpin:Destroy() flingSpin = nil end

	ViewOn = false
	FlingOn = false
	Camera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
end)
