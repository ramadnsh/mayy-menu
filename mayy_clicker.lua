-- MAYY CLICKER (auto click, menu ramping toggle switch)
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local guiParent
if gethui then
	local ok, result = pcall(gethui)
	if ok and result then guiParent = result end
end
if not guiParent then
	guiParent = LocalPlayer:WaitForChild("PlayerGui")
end
local oldGui = guiParent:FindFirstChild("MAYY_CLICKER") or CoreGui:FindFirstChild("MAYY_CLICKER")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MAYY_CLICKER"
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

local PINK = Color3.fromRGB(255, 105, 180)
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 240, 0, 258)
main.Position = UDim2.new(0.5, -120, 0.5, -129)
main.BackgroundColor3 = Color3.fromRGB(30, 25, 30)
main.BackgroundTransparency = 0.1
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
addCorner(main, 12)
local stroke = Instance.new("UIStroke", main)
stroke.Color = PINK
stroke.Thickness = 2

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MAYY CLICKER"
title.TextColor3 = PINK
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
local cpsValue = 10
local clickCount = 0

local countLabel = Instance.new("TextLabel", main)
countLabel.Size = UDim2.new(1, -16, 0, 30)
countLabel.Position = UDim2.new(0, 8, 0, 216)
countLabel.BackgroundColor3 = Color3.fromRGB(45, 38, 45)
countLabel.BorderSizePixel = 0
countLabel.Text = "Total klik: 0"
countLabel.TextColor3 = Color3.new(1, 1, 1)
countLabel.TextScaled = true
countLabel.Font = Enum.Font.GothamBold
addCorner(countLabel, 8)
rows["COUNT"] = countLabel

local function makeRow(name, i, hasTextbox)
	local row = Instance.new("Frame", main)
	row.Size = UDim2.new(1, -16, 0, 36)
	row.Position = UDim2.new(0, 8, 0, 42 + (i - 1) * 42)
	row.BackgroundColor3 = Color3.fromRGB(45, 38, 45)
	row.BorderSizePixel = 0
	addCorner(row, 8)
	rows[name] = row
	toggled[name] = false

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
		textbox.BackgroundColor3 = Color3.fromRGB(30, 25, 30)
		textbox.Text = tostring(cpsValue)
		textbox.TextColor3 = Color3.new(1, 1, 1)
		textbox.TextScaled = true
		textbox.Font = Enum.Font.GothamBold
		textbox.PlaceholderText = "CPS"
		textbox.BorderSizePixel = 0
		addCorner(textbox, 6)
		textbox.FocusLost:Connect(function()
			local val = tonumber(textbox.Text)
			if val and val > 0 then
				cpsValue = math.clamp(val, 1, 100)
				textbox.Text = tostring(cpsValue)
			else
				textbox.Text = tostring(cpsValue)
			end
		end)
	end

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
		switch.BackgroundColor3 = toggled[name] and PINK or Color3.fromRGB(120, 120, 120)
		knob.Position = toggled[name] and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
		if funcs[name] then funcs[name](toggled[name]) end
	end)
end


-- target klik yang bisa digeser dan ditambah (multi target)
local targets = {}
local function updateCount()
	countLabel.Text = "Total klik: " .. clickCount .. " | Target: " .. #targets
end
local function addTarget()
	local n = #targets + 1
	local marker = Instance.new("Frame", gui)
	marker.Size = UDim2.new(0, 46, 0, 46)
	marker.Position = UDim2.new(0.5, -23 + (n - 1) * 56, 0.5, -23)
	marker.BackgroundColor3 = PINK
	marker.BackgroundTransparency = 0.55
	marker.BorderSizePixel = 0
	marker.Active = false
	marker.ZIndex = 10
	addCorner(marker, 23)
	local num = Instance.new("TextLabel", marker)
	num.Size = UDim2.new(1, 0, 1, 0)
	num.BackgroundTransparency = 1
	num.Text = tostring(n)
	num.TextColor3 = Color3.new(1, 1, 1)
	num.TextScaled = true
	num.Font = Enum.Font.GothamBold
	num.ZIndex = 11
	-- geser marker manual (marker tidak menyerap sentuhan klik)
	local dragging = false
	local dragOffset = Vector2.zero
	marker.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragOffset = Vector2.new(input.Position.X, input.Position.Y) - marker.AbsolutePosition
		end
	end)
	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			marker.Position = UDim2.new(0, input.Position.X - dragOffset.X, 0, input.Position.Y - dragOffset.Y)
		end
	end)
	game:GetService("UserInputService").InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	local ring = Instance.new("UIStroke", marker)
	ring.Color = PINK
	ring.Thickness = 3
	table.insert(targets, marker)
	updateCount()
end
local function removeTarget()
	local marker = table.remove(targets)
	if marker then marker:Destroy() end
	updateCount()
end

local function makeButtonRow(name, i, color, callback)
	local row = Instance.new("TextButton", main)
	row.Size = UDim2.new(1, -16, 0, 36)
	row.Position = UDim2.new(0, 8, 0, 42 + (i - 1) * 42)
	row.BackgroundColor3 = color
	row.Text = name
	row.TextColor3 = Color3.new(1, 1, 1)
	row.TextScaled = true
	row.Font = Enum.Font.GothamBold
	row.BorderSizePixel = 0
	addCorner(row, 8)
	rows[name] = row
	row.MouseButton1Click:Connect(function()
		playClick()
		callback()
	end)
end

makeRow("AUTO CLICK", 1, true)
makeButtonRow("+ TAMBAH TARGET", 2, Color3.fromRGB(0, 170, 0), addTarget)
makeButtonRow("- HAPUS TARGET", 3, Color3.fromRGB(190, 40, 40), removeTarget)
makeButtonRow("RESET HITUNGAN", 4, Color3.fromRGB(45, 38, 45), function()
	clickCount = 0
	updateCount()
end)
addTarget()

-- tombol bulat kecil bergambar Nanat saat menu di-minimize
-- ganti AVATAR_IMAGE dengan asset id decal gambar Nanat kalau sudah di-upload ke Roblox
local AVATAR_IMAGE = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
local bubble = Instance.new("ImageButton", gui)
bubble.Size = UDim2.new(0, 56, 0, 56)
bubble.Position = UDim2.new(0, 16, 0.5, -28)
bubble.BackgroundColor3 = PINK
bubble.Image = AVATAR_IMAGE
bubble.BorderSizePixel = 0
bubble.Active = true
bubble.Draggable = true
bubble.Visible = false
bubble.ZIndex = 20
addCorner(bubble, 28)
local bubbleStroke = Instance.new("UIStroke", bubble)
bubbleStroke.Color = PINK
bubbleStroke.Thickness = 3

minimize.MouseButton1Click:Connect(function()
	playClick()
	main.Visible = false
	bubble.Visible = true
end)
bubble.MouseButton1Click:Connect(function()
	playClick()
	bubble.Visible = false
	main.Visible = true
end)

local targetIndex = 0
-- klik pakai simulasi sentuhan (bukan mouse), supaya tombol jump dan
-- joystick tidak hilang dan game tetap membaca kliknya
local function doClick()
	if #targets == 0 then return end
	targetIndex = targetIndex % #targets + 1
	local marker = targets[targetIndex]
	local pos = marker.AbsolutePosition + marker.AbsoluteSize / 2
	local touchId = 692346 + targetIndex
	pcall(function() VirtualInputManager:SendTouchEvent(touchId, 0, pos.X, pos.Y) end)
	task.wait(0.05)
	pcall(function() VirtualInputManager:SendTouchEvent(touchId, 2, pos.X, pos.Y) end)
	clickCount = clickCount + 1
	updateCount()
end

local clickLoop = false
funcs["AUTO CLICK"] = function(s)
	clickLoop = s
	if not s then return end
	task.spawn(function()
		while clickLoop do
			doClick()
			task.wait(1 / cpsValue)
		end
	end)
end
