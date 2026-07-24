-- LocalScript | Place in StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("OverseerUI")
if previous then previous:Destroy() end



local theme = {
	base = Color3.fromRGB(25, 28, 42),
	surface = Color3.fromRGB(38, 43, 61),
	surface2 = Color3.fromRGB(53, 59, 82),
	accent = Color3.fromRGB(137, 103, 255),
	accentDark = Color3.fromRGB(108, 82, 194),
	text = Color3.fromRGB(245, 246, 255),
	muted = Color3.fromRGB(189, 195, 218),
	line = Color3.fromRGB(108, 115, 145),
	green = Color3.fromRGB(77, 212, 151),
}

local themeGradients = {
	Default = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 244, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(232, 236, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 212, 245)),
	}),
	Ocean = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(210, 246, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(170, 220, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(132, 181, 246)),
	}),
	Sunset = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 226, 240)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 185, 218)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(228, 139, 191)),
	}),
	Forest = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(226, 255, 234)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(181, 237, 199)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(133, 196, 161)),
	}),
}
local selectedTheme = "Default"

local settings = {autoRefresh = true, animations = true}
local cards = {}
local lastRefresh = os.time()

local function tween(instance, properties, duration)
	if not settings.animations then
		for property, value in pairs(properties) do instance[property] = value end
		return
	end
	TweenService:Create(instance, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties):Play()
end

local function round(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = parent
end

local function outline(parent)
	local line = Instance.new("UIStroke")
	line.Color = theme.line
	line.Thickness = 1
	line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	line.Parent = parent
end

local function text(parent, value, size, color, font)
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Text = value
	item.TextSize = size or 14
	item.TextColor3 = color or theme.text
	item.Font = font or Enum.Font.Gotham
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.TextYAlignment = Enum.TextYAlignment.Center
	item.Parent = parent
	return item
end

local gui = Instance.new("ScreenGui")
gui.Name = "OverseerUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local window = Instance.new("Frame")
window.AnchorPoint = Vector2.new(.5, .5)
window.Position = UDim2.fromScale(.5, .5)
window.Size = UDim2.fromOffset(720, 480)
window.BackgroundColor3 = theme.base
window.ClipsDescendants = true
window.Parent = gui
round(window, 14)
outline(window)

local minimizedButton = Instance.new("TextButton")
minimizedButton.Name = "RestoreButton"
minimizedButton.Size = UDim2.fromScale(1, 1)
minimizedButton.BackgroundColor3 = theme.surface
minimizedButton.Text = "◉"
minimizedButton.TextColor3 = theme.accent
minimizedButton.TextSize = 25
minimizedButton.Font = Enum.Font.GothamBold
minimizedButton.Visible = false
minimizedButton.ZIndex = 20
minimizedButton.Parent = window
round(minimizedButton, 16)

local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "ResizeHandle"
resizeHandle.AnchorPoint = Vector2.new(1, 1)
resizeHandle.Position = UDim2.new(1, -7, 1, -7)
resizeHandle.Size = UDim2.fromOffset(20, 20)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Text = "↘"
resizeHandle.TextColor3 = theme.muted
resizeHandle.TextSize = 16
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.ZIndex = 15
resizeHandle.Parent = window

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 64)
top.BackgroundColor3 = theme.surface
top.Parent = window

local badge = Instance.new("Frame")
badge.Position = UDim2.fromOffset(18, 17)
badge.Size = UDim2.fromOffset(30, 30)
badge.BackgroundColor3 = theme.accent
badge.ClipsDescendants = true
badge.Parent = top
round(badge, 9)

local badgeImage = Instance.new("ImageLabel")
badgeImage.Name = "LocalPlayerHeadshot"
badgeImage.Size = UDim2.fromScale(1, 1)
badgeImage.BackgroundTransparency = 1
badgeImage.ScaleType = Enum.ScaleType.Crop
badgeImage.Parent = badge
round(badgeImage, 9)
task.spawn(function()
	local success, image = pcall(function()
		return Players:GetUserThumbnailAsync(
			Players.LocalPlayer.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size48x48
		)
	end)
	if success and badgeImage.Parent then
		badgeImage.Image = image
	end
end)

local appTitle = text(top, "Overseer", 19, theme.text, Enum.Font.GothamBold)
appTitle.Position = UDim2.fromOffset(59, 12)
appTitle.Size = UDim2.fromOffset(180, 23)
local appSub = text(top, "LIVE SERVER CONSOLE", 10, theme.muted, Enum.Font.GothamBold)
appSub.Position = UDim2.fromOffset(60, 35)
appSub.Size = UDim2.fromOffset(220, 16)

local minimize = Instance.new("TextButton")
minimize.Position = UDim2.new(1, -84, 0, 16)
minimize.Size = UDim2.fromOffset(32, 32)
minimize.BackgroundColor3 = theme.surface2
minimize.Text = "—"
minimize.TextColor3 = theme.text
minimize.TextSize = 18
minimize.Font = Enum.Font.GothamBold
minimize.Parent = top
round(minimize, 8)

local close = Instance.new("TextButton")
close.Position = UDim2.new(1, -46, 0, 16)
close.Size = UDim2.fromOffset(32, 32)
close.BackgroundColor3 = theme.surface2
close.Text = "×"
close.TextColor3 = theme.text
close.TextSize = 21
close.Font = Enum.Font.GothamBold
close.Parent = top
round(close, 8)

local navigation = Instance.new("Frame")
navigation.Position = UDim2.fromOffset(0, 64)
navigation.Size = UDim2.new(0, 190, 1, -64)
navigation.BackgroundColor3 = theme.surface
navigation.Parent = window

local navHeader = text(navigation, "NAVIGATION", 10, theme.muted, Enum.Font.GothamBold)
navHeader.Position = UDim2.fromOffset(19, 23)
navHeader.Size = UDim2.fromOffset(150, 15)

local function navButton(name, symbol, y)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Position = UDim2.fromOffset(12, y)
	button.Size = UDim2.new(1, -24, 0, 43)
	button.BackgroundColor3 = theme.surface
	button.Text = ""
	button.AutoButtonColor = false
	button.Parent = navigation
	round(button, 9)

	local icon = text(button, symbol, 16, theme.muted, Enum.Font.GothamBold)
	icon.Position = UDim2.fromOffset(13, 0)
	icon.Size = UDim2.fromOffset(25, 43)
	icon.TextXAlignment = Enum.TextXAlignment.Center

	local caption = text(button, name, 14, theme.muted, Enum.Font.GothamMedium)
	caption.Position = UDim2.fromOffset(48, 0)
	caption.Size = UDim2.new(1, -55, 1, 0)
	return button, icon, caption
end

local homeNav, homeIcon, homeCaption = navButton("Home", "⌂", 51)
local overseerNav, overseerIcon, overseerCaption = navButton("Overseer", "≡", 102)
local managementNav, managementIcon, managementCaption = navButton("Management", "!", 153)
local settingsNav, settingsIcon, settingsCaption = navButton("Settings", "⚙", 204)

local connection = Instance.new("Frame")
connection.Position = UDim2.new(0, 12, 1, -62)
connection.Size = UDim2.new(1, -24, 0, 44)
connection.BackgroundColor3 = theme.surface2
connection.Parent = navigation
round(connection, 9)
local dot = Instance.new("Frame")
dot.Position = UDim2.fromOffset(13, 16)
dot.Size = UDim2.fromOffset(9, 9)
dot.BackgroundColor3 = theme.green
dot.Parent = connection
round(dot, 10)
local serverStatus = text(connection, "Server connection active", 10, theme.muted)
serverStatus.Position = UDim2.fromOffset(30, 0)
serverStatus.Size = UDim2.new(1, -35, 1, 0)

local pageHolder = Instance.new("Frame")
pageHolder.Position = UDim2.fromOffset(190, 64)
pageHolder.Size = UDim2.new(1, -190, 1, -64)
pageHolder.BackgroundTransparency = 1
pageHolder.Parent = window

local function page(name)
	local value = Instance.new("Frame")
	value.Name = name
	value.Size = UDim2.fromScale(1, 1)
	value.BackgroundTransparency = 1
	value.Visible = false
	value.Parent = pageHolder
	return value
end

local home = page("Home")
local overseer = page("Overseer")
local management = page("Management")
local preferences = page("Settings")

-- Home page
local homeTitle = text(home, "Good to see you", 25, theme.text, Enum.Font.GothamBold)
homeTitle.Position = UDim2.fromOffset(27, 25)
homeTitle.Size = UDim2.fromOffset(300, 34)
local homeDesc = text(home, "Monitor your current server and review players' active pets.", 13, theme.muted)
homeDesc.Position = UDim2.fromOffset(28, 59)
homeDesc.Size = UDim2.new(1, -55, 0, 22)

local function statCard(x, titleValue, numberValue, tint)
	local box = Instance.new("Frame")
	box.Position = UDim2.fromOffset(x, 105)
	box.Size = UDim2.fromOffset(150, 95)
	box.BackgroundColor3 = theme.surface
	box.Parent = home
	round(box, 11)
	outline(box)
	local mini = text(box, titleValue, 11, theme.muted, Enum.Font.GothamMedium)
	mini.Position = UDim2.fromOffset(15, 14)
	mini.Size = UDim2.new(1, -30, 0, 18)
	local number = text(box, numberValue, 28, tint or theme.text, Enum.Font.GothamBold)
	number.Position = UDim2.fromOffset(15, 38)
	number.Size = UDim2.new(1, -30, 0, 38)
	return number
end

local onlineNumber = statCard(28, "PLAYERS ONLINE", "0", theme.green)
local petsNumber = statCard(190, "ACTIVE PETS", "0", theme.accent)
local refreshNumber = statCard(352, "LAST REFRESH", "Now", theme.text)

local quickPanel = Instance.new("Frame")
quickPanel.Position = UDim2.fromOffset(28, 225)
quickPanel.Size = UDim2.new(1, -56, 0, 150)
quickPanel.BackgroundColor3 = theme.surface
quickPanel.Parent = home
round(quickPanel, 11)
outline(quickPanel)
local quickTitle = text(quickPanel, "Quick actions", 15, theme.text, Enum.Font.GothamBold)
quickTitle.Position = UDim2.fromOffset(17, 14)
quickTitle.Size = UDim2.fromOffset(200, 22)
local quickDesc = text(quickPanel, "Use these controls to update your dashboard or inspect the server.", 12, theme.muted)
quickDesc.Position = UDim2.fromOffset(17, 38)
quickDesc.Size = UDim2.new(1, -34, 0, 19)

local function actionButton(parent, titleValue, descValue, x)
	local button = Instance.new("TextButton")
	button.Position = UDim2.fromOffset(x, 76)
	button.Size = UDim2.fromOffset(195, 55)
	button.BackgroundColor3 = theme.surface2
	button.Text = ""
	button.AutoButtonColor = false
	button.Parent = parent
	round(button, 8)
	local actionTitle = text(button, titleValue, 12, theme.text, Enum.Font.GothamMedium)
	actionTitle.Position = UDim2.fromOffset(12, 7)
	actionTitle.Size = UDim2.new(1, -24, 0, 18)
	local actionDesc = text(button, descValue, 10, theme.muted)
	actionDesc.Position = UDim2.fromOffset(12, 27)
	actionDesc.Size = UDim2.new(1, -24, 0, 17)
	button.MouseEnter:Connect(function() tween(button, {BackgroundColor3 = theme.accentDark}) end)
	button.MouseLeave:Connect(function() tween(button, {BackgroundColor3 = theme.surface2}) end)
	return button
end

local refreshButton = actionButton(quickPanel, "Refresh data", "Check pets right now", 17)
local openOverseer = actionButton(quickPanel, "Open Overseer", "View server player list", 224)

-- Overseer page
local listTitle = text(overseer, "Server roster", 23, theme.text, Enum.Font.GothamBold)
listTitle.Position = UDim2.fromOffset(24, 20)
listTitle.Size = UDim2.fromOffset(260, 32)
local listSub = text(overseer, "0 connected players", 12, theme.muted)
listSub.Position = UDim2.fromOffset(25, 52)
listSub.Size = UDim2.fromOffset(260, 18)

local refreshSmall = Instance.new("TextButton")
refreshSmall.Position = UDim2.new(1, -121, 0, 24)
refreshSmall.Size = UDim2.fromOffset(96, 33)
refreshSmall.BackgroundColor3 = theme.surface2
refreshSmall.Text = "Refresh"
refreshSmall.TextColor3 = theme.text
refreshSmall.TextSize = 12
refreshSmall.Font = Enum.Font.GothamMedium
refreshSmall.Parent = overseer
round(refreshSmall, 8)

local playerList = Instance.new("ScrollingFrame")
playerList.Position = UDim2.fromOffset(20, 86)
playerList.Size = UDim2.new(1, -40, 1, -106)
playerList.BackgroundTransparency = 1
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.ScrollBarImageColor3 = theme.accent
playerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
playerList.CanvasSize = UDim2.new()
playerList.Parent = overseer
local playerLayout = Instance.new("UIListLayout")
playerLayout.Padding = UDim.new(0, 8)
playerLayout.SortOrder = Enum.SortOrder.Name
playerLayout.Parent = playerList
local playerPadding = Instance.new("UIPadding")
playerPadding.PaddingLeft = UDim.new(0, 2)
playerPadding.PaddingRight = UDim.new(0, 2)
playerPadding.PaddingTop = UDim.new(0, 2)
playerPadding.PaddingBottom = UDim.new(0, 4)
playerPadding.Parent = playerList

-- Management page
local managementTitle = text(management, "Pet management", 23, theme.text, Enum.Font.GothamBold)
managementTitle.Position = UDim2.fromOffset(24, 20)
managementTitle.Size = UDim2.fromOffset(300, 32)
local managementSub = text(management, "Get notified when a player has too few of a selected pet.", 12, theme.muted)
managementSub.Position = UDim2.fromOffset(25, 52)
managementSub.Size = UDim2.new(1, -50, 0, 18)

local petPicker = Instance.new("TextButton")
petPicker.Position = UDim2.fromOffset(24, 92)
petPicker.Size = UDim2.new(0.55, -30, 0, 58)
petPicker.BackgroundColor3 = theme.surface
petPicker.Text = ""
petPicker.AutoButtonColor = false
petPicker.Parent = management
round(petPicker, 10)
outline(petPicker)
local petPickerTitle = text(petPicker, "Pets", 11, theme.muted, Enum.Font.GothamMedium)
petPickerTitle.Position = UDim2.fromOffset(13, 8)
petPickerTitle.Size = UDim2.new(1, -45, 0, 15)
local selectedPetLabel = text(petPicker, "Select a pet", 13, theme.text, Enum.Font.GothamMedium)
selectedPetLabel.Position = UDim2.fromOffset(13, 25)
selectedPetLabel.Size = UDim2.new(1, -45, 0, 22)
local petArrow = text(petPicker, "⌄", 17, theme.accent, Enum.Font.GothamBold)
petArrow.Position = UDim2.new(1, -32, 19/58, 0)
petArrow.Size = UDim2.fromOffset(20, 22)
petArrow.TextXAlignment = Enum.TextXAlignment.Center

local amountBox = Instance.new("TextBox")
amountBox.Position = UDim2.new(0.55, 6, 0, 92)
amountBox.Size = UDim2.new(0.45, -30, 0, 58)
amountBox.BackgroundColor3 = theme.surface
amountBox.Text = "1"
amountBox.PlaceholderText = "1"
amountBox.PlaceholderColor3 = theme.muted
amountBox.TextColor3 = theme.text
amountBox.TextSize = 16
amountBox.Font = Enum.Font.GothamMedium
amountBox.ClearTextOnFocus = false
amountBox.TextXAlignment = Enum.TextXAlignment.Center
amountBox.Parent = management
round(amountBox, 10)
outline(amountBox)
local amountTitle = text(amountBox, "Amount", 11, theme.muted, Enum.Font.GothamMedium)
amountTitle.Position = UDim2.fromOffset(13, 7)
amountTitle.Size = UDim2.new(1, -26, 0, 15)
amountBox.TextXAlignment = Enum.TextXAlignment.Center
amountBox.TextYAlignment = Enum.TextYAlignment.Center
amountBox.Text = "1"
amountBox.TextSize = 15
amountBox.TextEditable = true
amountBox.PlaceholderText = ""

local petSearch = Instance.new("TextBox")
petSearch.Position = UDim2.fromOffset(24, 155)
petSearch.Size = UDim2.new(0.55, -30, 0, 28)
petSearch.BackgroundColor3 = theme.surface2
petSearch.PlaceholderText = "Search pets..."
petSearch.PlaceholderColor3 = theme.muted
petSearch.Text = ""
petSearch.TextColor3 = theme.text
petSearch.TextSize = 11
petSearch.Font = Enum.Font.Gotham
petSearch.ClearTextOnFocus = false
petSearch.Visible = false
petSearch.ZIndex = 31
petSearch.Parent = management
round(petSearch, 8)
outline(petSearch)

local petMenu = Instance.new("ScrollingFrame")
petMenu.Position = UDim2.fromOffset(24, 187)
petMenu.Size = UDim2.new(0.55, -30, 0, 158)
petMenu.BackgroundColor3 = theme.surface2
petMenu.BorderSizePixel = 0
petMenu.ScrollBarThickness = 4
petMenu.ScrollBarImageColor3 = theme.accent
petMenu.Visible = false
petMenu.ZIndex = 30
petMenu.AutomaticCanvasSize = Enum.AutomaticSize.Y
petMenu.CanvasSize = UDim2.new()
petMenu.Parent = management
round(petMenu, 9)
outline(petMenu)
local petMenuLayout = Instance.new("UIListLayout")
petMenuLayout.Padding = UDim.new(0, 3)
petMenuLayout.Parent = petMenu
local petMenuPadding = Instance.new("UIPadding")
petMenuPadding.PaddingTop = UDim.new(0, 5)
petMenuPadding.PaddingBottom = UDim.new(0, 5)
petMenuPadding.PaddingLeft = UDim.new(0, 5)
petMenuPadding.PaddingRight = UDim.new(0, 5)
petMenuPadding.Parent = petMenu

local managementPets = {
	"BaldEagle", "Bear", "Bee", "BlackDragon", "Bunny", "Butterfly", "Deer", "Dog", "Dragonfly", "Firefly",
	"Fox", "Frog", "GoldenDragonfly", "Hedgehog", "IceSerpent", "Monkey", "Owl", "Raccoon", "Robin", "ShadowDragon",
	"Squirrel", "Swan", "Turkey", "Turtle", "Unicorn", "Wolf",
}
local selectedPet
local autoWarnEnabled = false

local function prettyPetName(name)
	return name:gsub("(%l)(%u)", "%1 %2")
end

local petChoices = {}
for _, petName in ipairs(managementPets) do
	local choice = Instance.new("TextButton")
	choice.Size = UDim2.new(1, 0, 0, 25)
	choice.BackgroundColor3 = theme.surface
	choice.Text = prettyPetName(petName)
	choice.TextColor3 = theme.text
	choice.TextSize = 11
	choice.Font = Enum.Font.GothamMedium
	choice.AutoButtonColor = false
	choice.ZIndex = 31
	choice.Parent = petMenu
	round(choice, 6)
	choice.MouseButton1Click:Connect(function()
		selectedPet = petName
		selectedPetLabel.Text = prettyPetName(petName)
		petMenu.Visible = false
		petSearch.Visible = false
		petArrow.Text = "⌄"
	end)
	petChoices[petName] = choice
end

petSearch:GetPropertyChangedSignal("Text"):Connect(function()
	local query = petSearch.Text:lower()
	for petName, choice in pairs(petChoices) do
		choice.Visible = query == "" or prettyPetName(petName):lower():find(query, 1, true) ~= nil
	end
end)

petPicker.MouseButton1Click:Connect(function()
	petMenu.Visible = not petMenu.Visible
	petSearch.Visible = petMenu.Visible
	if petMenu.Visible then
		petSearch.Text = ""
	end
	petArrow.Text = petMenu.Visible and "⌃" or "⌄"
end)

local warnRow = Instance.new("Frame")
warnRow.Position = UDim2.fromOffset(24, 170)
warnRow.Size = UDim2.new(1, -48, 0, 65)
warnRow.BackgroundColor3 = theme.surface
warnRow.Parent = management
round(warnRow, 10)
outline(warnRow)
local warnTitle = text(warnRow, "Auto warn notification", 13, theme.text, Enum.Font.GothamMedium)
warnTitle.Position = UDim2.fromOffset(14, 11)
warnTitle.Size = UDim2.new(1, -100, 0, 18)
local warnDescription = text(warnRow, "Show an alert until every player meets the selected amount.", 11, theme.muted)
warnDescription.Position = UDim2.fromOffset(14, 32)
warnDescription.Size = UDim2.new(1, -100, 0, 18)
local warnToggle = Instance.new("TextButton")
warnToggle.Position = UDim2.new(1, -57, .5, -13)
warnToggle.Size = UDim2.fromOffset(42, 26)
warnToggle.BackgroundColor3 = theme.line
warnToggle.Text = ""
warnToggle.AutoButtonColor = false
warnToggle.Parent = warnRow
round(warnToggle, 20)
local warnKnob = Instance.new("Frame")
warnKnob.Position = UDim2.fromOffset(4, 4)
warnKnob.Size = UDim2.fromOffset(18, 18)
warnKnob.BackgroundColor3 = theme.text
warnKnob.Parent = warnToggle
round(warnKnob, 20)

-- The compact notification stack sits on the right and is independent of the window size.
local notificationHolder = Instance.new("Frame")
notificationHolder.Name = "PetWarnings"
notificationHolder.AnchorPoint = Vector2.new(1, 0)
notificationHolder.Position = UDim2.new(1, -18, 0, 82)
notificationHolder.Size = UDim2.fromOffset(325, 380)
notificationHolder.BackgroundTransparency = 1
notificationHolder.ZIndex = 50
notificationHolder.Parent = gui
local warningCards = {}

local function displayWarnToggle()
	tween(warnToggle, {BackgroundColor3 = autoWarnEnabled and theme.accent or theme.line})
	tween(warnKnob, {Position = UDim2.fromOffset(autoWarnEnabled and 20 or 4, 4)})
end
warnToggle.MouseButton1Click:Connect(function()
	autoWarnEnabled = not autoWarnEnabled
	displayWarnToggle()
end)
displayWarnToggle()

amountBox.FocusLost:Connect(function()
	local value = math.floor(tonumber(amountBox.Text) or 1)
	amountBox.Text = tostring(math.clamp(value, 1, 6))
end)

-- Settings page
local settingsTitle = text(preferences, "Settings", 23, theme.text, Enum.Font.GothamBold)
settingsTitle.Position = UDim2.fromOffset(24, 20)
settingsTitle.Size = UDim2.fromOffset(260, 32)
local settingsSub = text(preferences, "Customize the local dashboard experience.", 12, theme.muted)
settingsSub.Position = UDim2.fromOffset(25, 52)
settingsSub.Size = UDim2.fromOffset(350, 18)

local settingsList = Instance.new("ScrollingFrame")
settingsList.Position = UDim2.fromOffset(20, 85)
settingsList.Size = UDim2.new(1, -40, 1, -105)
settingsList.BackgroundTransparency = 1
settingsList.BorderSizePixel = 0
settingsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsList.CanvasSize = UDim2.new()
settingsList.Parent = preferences
local settingsLayout = Instance.new("UIListLayout")
settingsLayout.Padding = UDim.new(0, 9)
settingsLayout.Parent = settingsList
local settingsPadding = Instance.new("UIPadding")
settingsPadding.PaddingLeft = UDim.new(0, 2)
settingsPadding.PaddingRight = UDim.new(0, 2)
settingsPadding.PaddingTop = UDim.new(0, 2)
settingsPadding.PaddingBottom = UDim.new(0, 4)
settingsPadding.Parent = settingsList

-- Every selectable theme, including Default, is applied as a UIGradient.
local function applyGradient(instance)
	if not (instance:IsA("Frame") or instance:IsA("TextButton")) then return end
	local gradient = instance:FindFirstChild("ThemeGradient")
	if not gradient then
		gradient = Instance.new("UIGradient")
		gradient.Name = "ThemeGradient"
		gradient.Rotation = 35
		gradient.Parent = instance
	end
	gradient.Color = themeGradients[selectedTheme]
end

local function applyButtonEffects(button)
	if not button:IsA("TextButton") or button:GetAttribute("HasButtonEffects") then return end
	button:SetAttribute("HasButtonEffects", true)

	local hoverStroke = Instance.new("UIStroke")
	hoverStroke.Name = "HoverOutline"
	hoverStroke.Color = Color3.fromRGB(255, 255, 255)
	hoverStroke.Thickness = 1
	hoverStroke.Transparency = 1
	hoverStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	hoverStroke.Parent = button

	local scale = Instance.new("UIScale")
	scale.Name = "ButtonClickScale"
	scale.Scale = 1
	scale.Parent = button

	button.MouseEnter:Connect(function()
		tween(hoverStroke, {Transparency = 0}, .12)
	end)
	button.MouseLeave:Connect(function()
		tween(hoverStroke, {Transparency = 1}, .12)
		tween(scale, {Scale = 1}, .1)
	end)
	button.MouseButton1Down:Connect(function()
		tween(scale, {Scale = .94}, .08)
	end)
	button.MouseButton1Up:Connect(function()
		tween(scale, {Scale = 1}, .12)
	end)
end

local function applyTheme(themeName)
	selectedTheme = themeName
	for _, instance in ipairs(gui:GetDescendants()) do
		applyGradient(instance)
		applyButtonEffects(instance)
	end
end

local function settingRow(titleValue, descriptionValue, default, changed)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -3, 0, 62)
	row.BackgroundColor3 = theme.surface
	row.Parent = settingsList
	round(row, 10)
	outline(row)
	local rowTitle = text(row, titleValue, 13, theme.text, Enum.Font.GothamMedium)
	rowTitle.Position = UDim2.fromOffset(15, 10)
	rowTitle.Size = UDim2.new(1, -115, 0, 18)
	local rowDesc = text(row, descriptionValue, 11, theme.muted)
	rowDesc.Position = UDim2.fromOffset(15, 30)
	rowDesc.Size = UDim2.new(1, -115, 0, 18)

	local toggle = Instance.new("TextButton")
	toggle.Position = UDim2.new(1, -57, .5, -13)
	toggle.Size = UDim2.fromOffset(42, 26)
	toggle.Text = ""
	toggle.AutoButtonColor = false
	toggle.Parent = row
	round(toggle, 20)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.Position = UDim2.fromOffset(4, 4)
	knob.BackgroundColor3 = theme.text
	knob.Parent = toggle
	round(knob, 20)

	local value = default
	local function display()
		tween(toggle, {BackgroundColor3 = value and theme.accent or theme.line})
		tween(knob, {Position = UDim2.fromOffset(value and 20 or 4, 4)})
	end
	toggle.MouseButton1Click:Connect(function()
		value = not value
		display()
		changed(value)
	end)
	display()
end

settingRow("Auto-refresh pets", "Recheck active pets every second.", true, function(value)
	settings.autoRefresh = value
end)
settingRow("Interface animations", "Enable button and panel transitions.", true, function(value)
	settings.animations = value
end)

local themeRow = Instance.new("Frame")
themeRow.Size = UDim2.new(1, -3, 0, 62)
themeRow.BackgroundColor3 = theme.surface
themeRow.ClipsDescendants = true
themeRow.Parent = settingsList
round(themeRow, 10)
outline(themeRow)

local themeTitle = text(themeRow, "Theme", 13, theme.text, Enum.Font.GothamMedium)
themeTitle.Position = UDim2.fromOffset(15, 10)
themeTitle.Size = UDim2.new(1, -110, 0, 18)
local themeCurrent = text(themeRow, "Default", 11, theme.muted)
themeCurrent.Position = UDim2.fromOffset(15, 30)
themeCurrent.Size = UDim2.new(1, -110, 0, 18)

local themeToggle = Instance.new("TextButton")
themeToggle.Position = UDim2.new(1, -70, .5, -15)
themeToggle.Size = UDim2.fromOffset(55, 30)
themeToggle.BackgroundColor3 = theme.surface2
themeToggle.Text = "Choose"
themeToggle.TextColor3 = theme.accent
themeToggle.TextSize = 10
themeToggle.Font = Enum.Font.GothamMedium
themeToggle.Parent = themeRow
round(themeToggle, 8)

local themeNames = {"Default", "Ocean", "Sunset", "Forest"}
local themeOpen = false
for index, name in ipairs(themeNames) do
	local option = Instance.new("TextButton")
	option.Position = UDim2.fromOffset(10, 58 + ((index - 1) * 27))
	option.Size = UDim2.new(1, -20, 0, 23)
	option.BackgroundColor3 = theme.surface2
	option.Text = name
	option.TextColor3 = theme.text
	option.TextSize = 11
	option.Font = Enum.Font.GothamMedium
	option.Parent = themeRow
	round(option, 7)
	option.MouseButton1Click:Connect(function()
		applyTheme(name)
		themeCurrent.Text = name
		themeOpen = false
		themeToggle.Text = "Choose"
		tween(themeRow, {Size = UDim2.new(1, -3, 0, 62)}, .2)
	end)
end

themeToggle.MouseButton1Click:Connect(function()
	themeOpen = not themeOpen
	themeToggle.Text = themeOpen and "Close" or "Choose"
	tween(themeRow, {Size = UDim2.new(1, -3, 0, themeOpen and 172 or 62)}, .2)
	if themeOpen then
		task.defer(function()
			local rowBottom = themeRow.AbsolutePosition.Y + themeRow.AbsoluteSize.Y
			local listBottom = settingsList.AbsolutePosition.Y + settingsList.AbsoluteSize.Y
			local extra = rowBottom - listBottom + 8
			if extra > 0 then
				settingsList.CanvasPosition += Vector2.new(0, extra)
			end
		end)
	end
end)

local function utilityButton(titleValue, descriptionValue, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -3, 0, 57)
	button.BackgroundColor3 = theme.surface2
	button.Text = ""
	button.AutoButtonColor = false
	button.Parent = settingsList
	round(button, 10)
	local bTitle = text(button, titleValue, 13, theme.text, Enum.Font.GothamMedium)
	bTitle.Position = UDim2.fromOffset(15, 9)
	bTitle.Size = UDim2.new(1, -30, 0, 18)
	local bDesc = text(button, descriptionValue, 11, theme.muted)
	bDesc.Position = UDim2.fromOffset(15, 28)
	bDesc.Size = UDim2.new(1, -30, 0, 17)
	button.MouseButton1Click:Connect(callback)
	button.MouseEnter:Connect(function() tween(button, {BackgroundColor3 = theme.accentDark}) end)
	button.MouseLeave:Connect(function() tween(button, {BackgroundColor3 = theme.surface2}) end)
end

utilityButton("Reset window position", "Move the dashboard back to screen center.", function()
	tween(window, {Position = UDim2.fromScale(.5, .5)}, .25)
end)

local function getPetData(player)
	local totals, activeCount = {}, 0
	local references = Workspace:FindFirstChild("PlayerPetReferences")
	local playerReferences = references and references:FindFirstChild(player.Name)
	if playerReferences then
		-- Only PetPart1 through PetPart6 are inspected.
		for index = 1, 6 do
			local petPart = playerReferences:FindFirstChild("PetPart" .. index)
			local species = petPart and petPart:GetAttribute("PetSpecies")
			if species and tostring(species) ~= "" then
				species = tostring(species)
				totals[species] = (totals[species] or 0) + 1
				activeCount += 1
			end
		end
	end
	local items = {}
	for species, amount in pairs(totals) do table.insert(items, species .. " x" .. amount) end
	table.sort(items)
	return #items > 0 and table.concat(items, "\n") or "No active pets found", activeCount, totals
end

local function warningAmount()
	return math.clamp(math.floor(tonumber(amountBox.Text) or 1), 1, 6)
end

local function repositionWarnings()
	local index = 0
	for _, player in ipairs(Players:GetPlayers()) do
		local warning = warningCards[player]
		if warning then
			index += 1
			tween(warning.frame, {Position = UDim2.new(1, 0, 0, (index - 1) * 72)}, .18)
		end
	end
end

local function removeWarning(player)
	local warning = warningCards[player]
	if not warning then return end
	warningCards[player] = nil
	tween(warning.frame, {Position = UDim2.new(1, 340, 0, warning.frame.Position.Y.Offset)}, .18)
	task.delay(.2, function()
		if warning.frame then warning.frame:Destroy() end
	end)
	repositionWarnings()
end

local function promptBlockPlayer(player)
	-- SetCore can briefly be unavailable while Roblox's CoreGui is loading.
	for _ = 1, 5 do
		local success = pcall(function()
			StarterGui:SetCore("PromptBlockPlayer", player)
		end)
		if success then return end
		task.wait(.2)
	end
end
local function teleportToPlayer(targetPlayer)
	local localPlayer = Players.LocalPlayer

	if not localPlayer.Character or not targetPlayer.Character then
		return
	end

	local myRoot = localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")

	if myRoot and targetRoot then
		myRoot.CFrame = targetRoot.CFrame * CFrame.new(3,0,0)
	end
end
local function showWarning(player, requiredAmount, petName, currentAmount)
	local pluralPet = prettyPetName(petName) .. (requiredAmount == 1 and "" or "s")

	local message = string.format(
		"%s has %d/%d %s",
		player.DisplayName,
		currentAmount,
		requiredAmount,
		pluralPet
	)
	local warning = warningCards[player]
	if warning then
		warning.message.Text = message
		return
	end

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(310, 64)
	frame.AnchorPoint = Vector2.new(1, 0)
	frame.Position = UDim2.new(1, 340, 0, 0)
	frame.BackgroundColor3 = theme.surface2
	frame.Active = true
	frame.ZIndex = 51
	frame.Parent = notificationHolder
	round(frame, 10)
	outline(frame)
	applyGradient(frame)

	local accent = Instance.new("Frame")
	accent.Position = UDim2.fromOffset(0, 10)
	accent.Size = UDim2.fromOffset(4, 44)
	accent.BackgroundColor3 = theme.accent
	accent.ZIndex = 52
	accent.Parent = frame
	round(accent, 4)
	local alertTitle = text(frame, "PET ALERT", 9, theme.accent, Enum.Font.GothamBold)	alertTitle.Position = UDim2.fromOffset(16, 9)
	alertTitle.Size = UDim2.new(1, -28, 0, 15)
	alertTitle.ZIndex = 52
	local alertMessage = text(frame, message .. "\nUse the buttons below.", 12, theme.text, Enum.Font.GothamMedium)	alertMessage.Position = UDim2.fromOffset(16, 27)
	alertMessage.Size = UDim2.new(1, -180, 0, 26)
	alertMessage.TextWrapped = true
	alertMessage.TextYAlignment = Enum.TextYAlignment.Top
	alertMessage.ZIndex = 52
	local tpButton = Instance.new("TextButton")
	local blockButton = Instance.new("TextButton")
blockButton.Size = UDim2.fromOffset(74,22)
blockButton.Position = UDim2.new(1,-164,1,-30)
blockButton.BackgroundColor3 = Color3.fromRGB(190,70,70)
blockButton.Text = "Block"
blockButton.TextColor3 = theme.text
blockButton.TextSize = 10
blockButton.Font = Enum.Font.GothamMedium
blockButton.ZIndex = 53
blockButton.Parent = frame
round(blockButton,6)

blockButton.MouseButton1Click:Connect(function()
	task.spawn(promptBlockPlayer, player)
end)
tpButton.Size = UDim2.fromOffset(74,22)
tpButton.Position = UDim2.new(1,-84,1,-30)
tpButton.BackgroundColor3 = theme.accentDark
tpButton.Text = "Teleport"
tpButton.TextColor3 = theme.text
tpButton.TextSize = 10
tpButton.Font = Enum.Font.GothamMedium
tpButton.ZIndex = 53
tpButton.Parent = frame
round(tpButton,6)

tpButton.MouseButton1Click:Connect(function()
	teleportToPlayer(player)
end)
	local hover = Instance.new("UIStroke")
	hover.Color = Color3.fromRGB(255, 255, 255)
	hover.Thickness = 1
	hover.Transparency = 1
	hover.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	hover.Parent = frame
	local warningScale = Instance.new("UIScale")
	warningScale.Parent = frame
	frame.MouseEnter:Connect(function()
		tween(hover, {Transparency = 0}, .12)
		tween(warningScale, {Scale = 1.03}, .12)
	end)
	frame.MouseLeave:Connect(function()
		tween(hover, {Transparency = 1}, .12)
		tween(warningScale, {Scale = 1}, .12)
	end)

	warningCards[player] = {frame = frame, message = alertMessage}
	repositionWarnings()
end

local function evaluateWarnings()
	if not autoWarnEnabled or not selectedPet then
		local removeList = {}
		for player in pairs(warningCards) do table.insert(removeList, player) end
		for _, player in ipairs(removeList) do removeWarning(player) end
		return
	end

local requiredAmount = warningAmount()

for _, player in ipairs(Players:GetPlayers()) do
	local _, _, totals = getPetData(player)
	local currentAmount = totals[selectedPet] or 0

	if currentAmount < requiredAmount then
		showWarning(player, requiredAmount, selectedPet, currentAmount)
	else
		removeWarning(player)
	end
end

	local connected = {}
	for _, player in ipairs(Players:GetPlayers()) do connected[player] = true end
	local removeList = {}
	for player in pairs(warningCards) do
		if not connected[player] then table.insert(removeList, player) end
	end
	for _, player in ipairs(removeList) do removeWarning(player) end
end

local function updateDashboard()
	local allPlayers = Players:GetPlayers()
	local totalPets = 0
	for _, player in ipairs(allPlayers) do
		local _, amount = getPetData(player)
		totalPets += amount
		if cards[player] then cards[player].pets.Text = getPetData(player) end
	end
	onlineNumber.Text = tostring(#allPlayers)
	petsNumber.Text = tostring(totalPets)
	listSub.Text = #allPlayers .. " connected player" .. (#allPlayers == 1 and "" or "s")
	lastRefresh = os.time()
	refreshNumber.Text = "Now"
end

local function addCard(player)
	if cards[player] then return end
	local card = Instance.new("Frame")
	card.Name = player.Name
	card.Size = UDim2.new(1, -3, 0, 54)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = theme.surface
	card.Parent = playerList
	round(card, 10)
	outline(card)

	local avatar = Instance.new("Frame")
	avatar.Position = UDim2.fromOffset(12, 12)
	avatar.Size = UDim2.fromOffset(30, 30)
	avatar.BackgroundColor3 = theme.accentDark
	avatar.ClipsDescendants = true
	avatar.Parent = card
	round(avatar, 9)

	-- Use the player's Roblox headshot. The colored square remains only as a brief
	-- fallback while the thumbnail is loading.
	local avatarImage = Instance.new("ImageLabel")
	avatarImage.Name = "Headshot"
	avatarImage.Size = UDim2.fromScale(1, 1)
	avatarImage.BackgroundTransparency = 1
	avatarImage.ScaleType = Enum.ScaleType.Crop
	avatarImage.Parent = avatar
	round(avatarImage, 9)
	task.spawn(function()
		local success, image = pcall(function()
			return Players:GetUserThumbnailAsync(
				player.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size48x48
			)
		end)
		if success and avatarImage.Parent then
			avatarImage.Image = image
		end
	end)

	local displayName = text(card, player.DisplayName, 13, theme.text, Enum.Font.GothamMedium)
	displayName.Position = UDim2.fromOffset(52, 8)
	displayName.Size = UDim2.new(1, -175, 0, 19)
	local username = text(card, "@" .. player.Name, 10, theme.muted)
	username.Position = UDim2.fromOffset(52, 28)
	username.Size = UDim2.new(1, -175, 0, 16)
	username.Visible = true

	local petsButton = Instance.new("TextButton")
	petsButton.Position = UDim2.new(1, -106, 0, 12)
	petsButton.Size = UDim2.fromOffset(92, 30)
	petsButton.BackgroundColor3 = theme.surface2
	petsButton.Text = "Pets  +"
	petsButton.TextColor3 = theme.accent
	petsButton.TextSize = 11
	petsButton.Font = Enum.Font.GothamMedium
	petsButton.Parent = card
	round(petsButton, 8)

	petsButton.Position = UDim2.new(1, -206, 0, 12)

	local kickButton = Instance.new("TextButton")
	kickButton.Position = UDim2.new(1, -106, 0, 12)
	kickButton.Size = UDim2.fromOffset(92, 30)
	kickButton.BackgroundColor3 = theme.surface2
	kickButton.Text = "Kick"
	kickButton.TextColor3 = Color3.fromRGB(255,120,120)
	kickButton.TextSize = 11
	kickButton.Font = Enum.Font.GothamMedium
	kickButton.Parent = card
	round(kickButton, 8)
	local tpButton = Instance.new("TextButton")
tpButton.Position = UDim2.new(1, -306, 0, 12)
tpButton.Size = UDim2.fromOffset(92,30)
tpButton.BackgroundColor3 = theme.surface2
tpButton.Text = "Teleport"
tpButton.TextColor3 = theme.green
tpButton.TextSize = 11
tpButton.Font = Enum.Font.GothamMedium
tpButton.Parent = card
round(tpButton,8)

tpButton.MouseButton1Click:Connect(function()
	teleportToPlayer(player)
end)
	local petBox = Instance.new("Frame")
	petBox.Position = UDim2.fromOffset(12, 60)
	petBox.Size = UDim2.new(1, -24, 0, 0)
	petBox.AutomaticSize = Enum.AutomaticSize.Y
	petBox.BackgroundColor3 = theme.base
	petBox.Visible = false
	petBox.Parent = card
	round(petBox, 8)
	local pets = text(petBox, getPetData(player), 11, theme.muted)
	pets.Position = UDim2.fromOffset(11, 8)
	pets.Size = UDim2.new(1, -22, 0, 19)
	pets.AutomaticSize = Enum.AutomaticSize.Y
	pets.TextWrapped = true
	pets.TextYAlignment = Enum.TextYAlignment.Top

	petsButton.MouseButton1Click:Connect(function()
		local open = not petBox.Visible
		petBox.Visible = open
		petsButton.Text = open and "Pets  −" or "Pets  +"
		pets.Text = getPetData(player)
		if open then
			petBox.BackgroundTransparency = 1
			tween(petBox, {BackgroundTransparency = 0}, .18)
		end
	end)

kickButton.MouseButton1Click:Connect(function()
	promptBlockPlayer(player)
end)

	cards[player] = {card = card, username = username, pets = pets}
	card.BackgroundTransparency = 1
	tween(card, {BackgroundTransparency = 0}, .22)
	applyGradient(card)
	for _, instance in ipairs(card:GetDescendants()) do
		applyGradient(instance)
		applyButtonEffects(instance)
	end
end

local function removeCard(player)
	local data = cards[player]
	if not data then return end
	cards[player] = nil
	tween(data.card, {BackgroundTransparency = 1}, .15)
	task.delay(.16, function() if data.card then data.card:Destroy() end end)
end

local currentPage = ""
local function showPage(name)
	if currentPage == name then return end
	currentPage = name
	for _, item in ipairs(pageHolder:GetChildren()) do
		if item:IsA("Frame") then item.Visible = item.Name == name end
	end
	local selected = {
		Home = {homeNav, homeIcon, homeCaption},
		Overseer = {overseerNav, overseerIcon, overseerCaption},
		Management = {managementNav, managementIcon, managementCaption},
		Settings = {settingsNav, settingsIcon, settingsCaption},
	}
	for key, controls in pairs(selected) do
		local active = key == name
		tween(controls[1], {BackgroundColor3 = active and theme.accentDark or theme.surface})
		controls[2].TextColor3 = active and theme.text or theme.muted
		controls[3].TextColor3 = active and theme.text or theme.muted
	end
end

homeNav.MouseButton1Click:Connect(function() showPage("Home") end)
overseerNav.MouseButton1Click:Connect(function() showPage("Overseer") end)
managementNav.MouseButton1Click:Connect(function() showPage("Management") end)
settingsNav.MouseButton1Click:Connect(function() showPage("Settings") end)
openOverseer.MouseButton1Click:Connect(function() showPage("Overseer") end)
refreshButton.MouseButton1Click:Connect(updateDashboard)
refreshSmall.MouseButton1Click:Connect(updateDashboard)

local minimized = false
local expandedSize = Vector2.new(720, 480)

local function setMinimized(value)
	minimized = value
	if minimized then
		expandedSize = Vector2.new(window.Size.X.Offset, window.Size.Y.Offset)
		top.Visible = false
		navigation.Visible = false
		pageHolder.Visible = false
		resizeHandle.Visible = false
		minimizedButton.Visible = true
		tween(window, {Size = UDim2.fromOffset(56, 56)}, .25)
	else
		minimizedButton.Visible = false
		tween(window, {Size = UDim2.fromOffset(expandedSize.X, expandedSize.Y)}, .25)
		task.delay(settings.animations and .2 or 0, function()
			if not minimized and window.Parent then
				top.Visible = true
				navigation.Visible = true
				pageHolder.Visible = true
				resizeHandle.Visible = true
			end
		end)
	end
end

minimize.MouseButton1Click:Connect(function()
	setMinimized(true)
end)
close.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

local minimizedWasDragged = false
minimizedButton.MouseButton1Click:Connect(function()
	if minimizedWasDragged then
		minimizedWasDragged = false
		return
	end
	setMinimized(false)
end)

local dragging, resizing = false, false
local dragStart, startPosition, startSize
local dragFromMinimized = false
local function beginDrag(input, fromMinimized)
	dragFromMinimized = fromMinimized == true
	if dragFromMinimized then minimizedWasDragged = false end
	dragging, dragStart, startPosition = true, input.Position, window.Position
	input.Changed:Connect(function()
		if input.UserInputState == Enum.UserInputState.End then dragging = false end
	end)
end

top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag(input, false)
	end
end)
minimizedButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		beginDrag(input, true)
	end
end)
resizeHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		resizing, dragStart = true, input.Position
		startSize = Vector2.new(window.Size.X.Offset, window.Size.Y.Offset)
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then resizing = false end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
	if dragging then
		local delta = input.Position - dragStart
		if dragFromMinimized and delta.Magnitude > 3 then
			minimizedWasDragged = true
		end
		window.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
	elseif resizing and not minimized then
		local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
		local delta = input.Position - dragStart
		local width = math.clamp(startSize.X + delta.X, 520, math.max(520, viewport.X - 40))
		local height = math.clamp(startSize.Y + delta.Y, 360, math.max(360, viewport.Y - 40))
		window.Size = UDim2.fromOffset(width, height)
		expandedSize = Vector2.new(width, height)
	end
end)

for _, player in ipairs(Players:GetPlayers()) do addCard(player) end
applyTheme("Default")
updateDashboard()
showPage("Home")

Players.PlayerAdded:Connect(function(player)
	addCard(player)
	updateDashboard()
	evaluateWarnings()
end)
Players.PlayerRemoving:Connect(function(player)
	removeCard(player)
	removeWarning(player)
	task.defer(updateDashboard)
end)

task.spawn(function()
	while gui.Parent do
		task.wait(1)
		if settings.autoRefresh then updateDashboard() end
		evaluateWarnings()
		local elapsed = os.time() - lastRefresh
		if elapsed > 0 then refreshNumber.Text = elapsed .. "s ago" end
	end
end)
