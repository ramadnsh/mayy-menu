-- MAYY GUI (menu ramping, toggle switch)
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer

-- tempat GUI: gethui() kalau ada, kalau tidak PlayerGui (CoreGui sering diblokir)
local guiParent
if gethui then
	local ok, result = pcall(gethui)
	if ok and result then guiParent = result end
end
if not guiParent then
	guiParent = LocalPlayer:WaitForChild("PlayerGui")
end
local oldGui = guiParent:FindFirstChild("MAYY_GUI") or CoreGui:FindFirstChild("MAYY_GUI")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MAYY_GUI"
gui.Parent = guiParent
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local clickSound = Instance.new("Sound", SoundService)
clickSound.SoundId = "rbxassetid://9118823105"
clickSound.Volume = 1
local function playClick() clickSound:Play() end

local function addCorner(obj, r)
	local c = Instance.new("UICorner", obj)
	c.CornerRadius = UDim.new(0, r)
end

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 240, 0, 300)
main.Position = UDim2.new(0.5, -120, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
main.BackgroundTransparency = 0.1
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
addCorner(main, 12)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MAYY MENU"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left

local minimize = Instance.new("TextButton", main)
minimize.Size = UDim2.new(0, 28, 0, 28)
minimize.Position = UDim2.new(1, -34, 0, 4)
minimize.BackgroundTransparency = 1
minimize.Text = "-"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.Font = Enum.Font.GothamBold
minimize.TextScaled = true

local toggled, funcs, rows = {}, {}, {}
local minimizedState = false
local names = {"FLY", "SPEEDHACK", "NOCLIP", "INFINITY JUMP", "ATUR TOMBOL JUMP"}

local speedValue = 100
local flySpeedValue = 50

for i, name in ipairs(names) do
	local y = 42 + (i - 1) * 42
	local row = Instance.new("Frame", main)
	row.Size = UDim2.new(1, -16, 0, 36)
	row.Position = UDim2.new(0, 8, 0, y)
	row.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	row.BorderSizePixel = 0
	addCorner(row, 8)
	rows[name] = row
	toggled[name] = false

	local hasTextbox = (name == "FLY" or name == "SPEEDHACK")
	local label = Instance.new("TextLabel", row)
	label.Size = UDim2.new(0, hasTextbox and 92 or 150, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = name
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment = Enum.TextXAlignment.Left

	if hasTextbox then
		local textbox = Instance.new("TextBox", row)
		textbox.Size = UDim2.new(0, 52, 0, 26)
		textbox.Position = UDim2.new(0, 104, 0.5, -13)
		textbox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		textbox.Text = tostring(name == "FLY" and flySpeedValue or speedValue)
		textbox.TextColor3 = Color3.new(1, 1, 1)
		textbox.TextScaled = true
		textbox.Font = Enum.Font.GothamBold
		textbox.PlaceholderText = name == "FLY" and "Fly" or "Speed"
		textbox.BorderSizePixel = 0
		addCorner(textbox, 6)
		textbox.FocusLost:Connect(function()
			local val = tonumber(textbox.Text)
			if val and val > 0 then
				if name == "FLY" then flySpeedValue = val else speedValue = val end
				if toggled[name] and funcs[name] then funcs[name](true) end
			else
				textbox.Text = tostring(name == "FLY" and flySpeedValue or speedValue)
			end
		end)
	end

	-- toggle switch kecil (pill + knob)
	local switch = Instance.new("TextButton", row)
	switch.Size = UDim2.new(0, 48, 0, 26)
	switch.Position = UDim2.new(1, -56, 0.5, -13)
	switch.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
	switch.Text = ""
	switch.BorderSizePixel = 0
	addCorner(switch, 13)
	local knob = Instance.new("Frame", switch)
	knob.Size = UDim2.new(0, 20, 0, 20)
	knob.Position = UDim2.new(0, 3, 0.5, -10)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	addCorner(knob, 10)

	switch.MouseButton1Click:Connect(function()
		playClick()
		toggled[name] = not toggled[name]
		switch.BackgroundColor3 = toggled[name] and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(120, 120, 120)
		knob.Position = toggled[name] and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
		if funcs[name] then funcs[name](toggled[name]) end
	end)
end

-- ukuran tombol jump
local jumpSizeValue = 70
local function getJumpButton()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return nil end
	local touchGui = playerGui:FindFirstChild("TouchGui")
	if not touchGui then return nil end
	local controlFrame = touchGui:FindFirstChild("TouchControlFrame")
	if not controlFrame then return nil end
	return controlFrame:FindFirstChild("JumpButton")
end
local function applyJumpSize()
	local jumpButton = getJumpButton()
	if jumpButton then
		jumpButton.Size = UDim2.new(0, jumpSizeValue, 0, jumpSizeValue)
	end
end

local sizeRow = Instance.new("Frame", main)
sizeRow.Size = UDim2.new(1, -16, 0, 36)
sizeRow.Position = UDim2.new(0, 8, 0, 252)
sizeRow.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
sizeRow.BorderSizePixel = 0
addCorner(sizeRow, 8)
rows["UKURAN JUMP"] = sizeRow

local sizeLabel = Instance.new("TextLabel", sizeRow)
sizeLabel.Size = UDim2.new(0, 92, 1, 0)
sizeLabel.Position = UDim2.new(0, 10, 0, 0)
sizeLabel.BackgroundTransparency = 1
sizeLabel.Text = "UKURAN JUMP"
sizeLabel.TextColor3 = Color3.new(1, 1, 1)
sizeLabel.TextScaled = true
sizeLabel.Font = Enum.Font.GothamBold
sizeLabel.TextXAlignment = Enum.TextXAlignment.Left

local jumpSizeTextbox = Instance.new("TextBox", sizeRow)
jumpSizeTextbox.Size = UDim2.new(0, 46, 0, 26)
jumpSizeTextbox.Position = UDim2.new(0, 140, 0.5, -13)
jumpSizeTextbox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
jumpSizeTextbox.Text = tostring(jumpSizeValue)
jumpSizeTextbox.TextColor3 = Color3.new(1, 1, 1)
jumpSizeTextbox.TextScaled = true
jumpSizeTextbox.Font = Enum.Font.GothamBold
jumpSizeTextbox.BorderSizePixel = 0
addCorner(jumpSizeTextbox, 6)

local function setJumpSize(val)
	jumpSizeValue = math.clamp(val, 30, 150)
	jumpSizeTextbox.Text = tostring(jumpSizeValue)
	applyJumpSize()
end
local function makeSizeButton(text, x)
	local b = Instance.new("TextButton", sizeRow)
	b.Size = UDim2.new(0, 28, 0, 26)
	b.Position = UDim2.new(0, x, 0.5, -13)
	b.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.BorderSizePixel = 0
	addCorner(b, 6)
	return b
end
makeSizeButton("-", 106).MouseButton1Click:Connect(function() playClick() setJumpSize(jumpSizeValue - 5) end)
makeSizeButton("+", 190).MouseButton1Click:Connect(function() playClick() setJumpSize(jumpSizeValue + 5) end)
jumpSizeTextbox.FocusLost:Connect(function()
	local val = tonumber(jumpSizeTextbox.Text)
	if val and val > 0 then setJumpSize(val) else jumpSizeTextbox.Text = tostring(jumpSizeValue) end
end)

minimize.MouseButton1Click:Connect(function()
	playClick()
	minimizedState = not minimizedState
	for _, r in pairs(rows) do r.Visible = not minimizedState end
	main.Size = minimizedState and UDim2.new(0, 240, 0, 36) or UDim2.new(0, 240, 0, 300)
end)

-- tombol UP/DOWN melayang, muncul saat FLY aktif
local function makeFlyButton(text, yOffset, color)
	local b = Instance.new("TextButton", gui)
	b.Size = UDim2.new(0, 70, 0, 50)
	b.Position = UDim2.new(1, -160, 0.5, yOffset)
	b.BackgroundColor3 = color
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.BorderSizePixel = 0
	b.Visible = false
	addCorner(b, 10)
	return b
end
local flyUpBtn = makeFlyButton("UP", -60, Color3.fromRGB(0, 200, 0))
local flyDownBtn = makeFlyButton("DOWN", 0, Color3.fromRGB(200, 0, 0))
local flyVertical = 0
flyUpBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then flyVertical = 1 end end)
flyUpBtn.InputEnded:Connect(function() if flyVertical == 1 then flyVertical = 0 end end)
flyDownBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then flyVertical = -1 end end)
flyDownBtn.InputEnded:Connect(function() if flyVertical == -1 then flyVertical = 0 end end)

local flyConn, flyBV, flyBG
funcs["FLY"] = function(s)
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
	flyUpBtn.Visible = s
	flyDownBtn.Visible = s
	flyVertical = 0
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = s end
	if not s then return end
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not hum then return end
	flyBV = Instance.new("BodyVelocity", root)
	flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	flyBV.Velocity = Vector3.new(0, 0, 0)
	flyBG = Instance.new("BodyGyro", root)
	flyBG.P = 9e4
	flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	flyBG.CFrame = root.CFrame
	flyConn = RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		local vertical = flyVertical
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical = 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vertical = -1 end
		local dir = hum.MoveDirection + Vector3.new(0, vertical, 0)
		if dir.Magnitude > 0 then dir = dir.Unit end
		flyBV.Velocity = dir * flySpeedValue
		flyBG.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
	end)
end

funcs["SPEEDHACK"] = function(s)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = s and speedValue or 16
	end
end

local noclipConn
funcs["NOCLIP"] = function(s)
	if s then
		noclipConn = RunService.Stepped:Connect(function()
			local char = LocalPlayer.Character
			if not char then return end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end)
	elseif noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
end

funcs["INFINITY JUMP"] = function(s)
	if s then
		_G.JC = UserInputService.JumpRequest:Connect(function()
			local char = LocalPlayer.Character
			local h = char and char:FindFirstChildOfClass("Humanoid")
			if h then h:ChangeState("Jumping") end
		end)
	elseif _G.JC then
		_G.JC:Disconnect()
		_G.JC = nil
	end
end

local jumpDragConns = {}
local jumpStroke
funcs["ATUR TOMBOL JUMP"] = function(s)
	for _, conn in ipairs(jumpDragConns) do conn:Disconnect() end
	jumpDragConns = {}
	if jumpStroke then jumpStroke:Destroy() jumpStroke = nil end
	if not s then return end
	local jumpButton = getJumpButton()
	if not jumpButton then return end
	applyJumpSize()
	jumpStroke = Instance.new("UIStroke")
	jumpStroke.Color = Color3.fromRGB(0, 255, 0)
	jumpStroke.Thickness = 3
	jumpStroke.Parent = jumpButton
	local dragging = false
	table.insert(jumpDragConns, jumpButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
		end
	end))
	table.insert(jumpDragConns, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			jumpButton.AnchorPoint = Vector2.new(0.5, 0.5)
			jumpButton.Position = UDim2.new(0, input.Position.X, 0, input.Position.Y)
		end
	end))
	table.insert(jumpDragConns, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end))
end

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	for _, name in ipairs(names) do
		if toggled[name] then funcs[name](true) end
	end
	applyJumpSize()
end)
