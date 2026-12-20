--[[
  XVERSE™ Map & Zone UI — Client
  ThrillFusion Group™ | One Platform. All the Thrill.

  World map overlay, zone transition effects, and teleport menu.
  All zones are FREE to explore.
]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared    = ReplicatedStorage:WaitForChild("Shared")
local Data      = require(Shared.Data)
local WorldData = Data.WorldData

local Remotes      = ReplicatedStorage:WaitForChild("DirtstormRemotes")
local TeleportEvt  = Remotes:WaitForChild("Teleport")
local ZoneEntryEvt = Remotes:WaitForChild("ZoneEntry")
local NotifyEvt    = Remotes:WaitForChild("Notify")

--------------------------------------------------------------------------------
-- UI HELPERS
--------------------------------------------------------------------------------
local function makeCorner(parent, r)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 10); c.Parent = parent
end

local function makeStroke(parent, color, t)
	local s = Instance.new("UIStroke"); s.Color = color or Color3.fromRGB(60, 60, 70)
	s.Thickness = t or 1; s.Parent = parent
end

--------------------------------------------------------------------------------
-- MAIN GUI
--------------------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "XverseMap"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = playerGui

--------------------------------------------------------------------------------
-- ZONE BANNER (top — shows current zone)
--------------------------------------------------------------------------------
local banner = Instance.new("Frame")
banner.Name = "ZoneBanner"
banner.Size = UDim2.new(0, 500, 0, 65)
banner.Position = UDim2.new(0.5, -250, 0, -70) -- starts offscreen
banner.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
banner.BackgroundTransparency = 0.15
banner.Parent = gui
makeCorner(banner, 14)
makeStroke(banner, Color3.fromRGB(245, 179, 24), 2)

local bannerIcon = Instance.new("TextLabel")
bannerIcon.Size = UDim2.fromOffset(50, 50)
bannerIcon.Position = UDim2.fromOffset(10, 8)
bannerIcon.BackgroundTransparency = 1
bannerIcon.Text = "🌐"
bannerIcon.TextScaled = true
bannerIcon.Parent = banner

local bannerTitle = Instance.new("TextLabel")
bannerTitle.Size = UDim2.new(1, -70, 0, 30)
bannerTitle.Position = UDim2.fromOffset(60, 6)
bannerTitle.BackgroundTransparency = 1
bannerTitle.Text = "XVERSE PLAZA"
bannerTitle.TextScaled = true
bannerTitle.Font = Enum.Font.GothamBold
bannerTitle.TextColor3 = Color3.fromRGB(255, 194, 32)
bannerTitle.TextXAlignment = Enum.TextXAlignment.Left
bannerTitle.Parent = banner

local bannerSub = Instance.new("TextLabel")
bannerSub.Size = UDim2.new(1, -70, 0, 20)
bannerSub.Position = UDim2.fromOffset(60, 38)
bannerSub.BackgroundTransparency = 1
bannerSub.Text = "One Platform. All the Thrill."
bannerSub.TextScaled = true
bannerSub.Font = Enum.Font.Gotham
bannerSub.TextColor3 = Color3.fromRGB(180, 180, 190)
bannerSub.TextXAlignment = Enum.TextXAlignment.Left
bannerSub.Parent = banner

local function showBanner(zoneName, subtitle, icon, color)
	bannerTitle.Text = zoneName or "XVERSE"
	bannerSub.Text = subtitle or ""
	bannerIcon.Text = icon or "🌐"
	bannerTitle.TextColor3 = color or Color3.fromRGB(255, 194, 32)

	-- Slide in
	banner.Position = UDim2.new(0.5, -250, 0, -70)
	TweenService:Create(banner, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = UDim2.new(0.5, -250, 0, 10) }):Play()

	-- Auto-hide after 4 seconds
	task.delay(4, function()
		TweenService:Create(banner, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(0.5, -250, 0, -70) }):Play()
	end)
end

--------------------------------------------------------------------------------
-- WORLD MAP (toggle with M key or map button)
--------------------------------------------------------------------------------
local mapOpen = false

local mapOverlay = Instance.new("Frame")
mapOverlay.Name = "MapOverlay"
mapOverlay.Size = UDim2.fromScale(1, 1)
mapOverlay.BackgroundColor3 = Color3.fromRGB(5, 5, 10)
mapOverlay.BackgroundTransparency = 0.3
mapOverlay.Visible = false
mapOverlay.Parent = gui

local mapPanel = Instance.new("Frame")
mapPanel.Name = "MapPanel"
mapPanel.Size = UDim2.new(.94, 0, .82, 0)
mapPanel.AnchorPoint = Vector2.new(.5,.5)
mapPanel.Position = UDim2.fromScale(.5,.5)
local sizeLimit = Instance.new("UISizeConstraint"); sizeLimit.MaxSize = Vector2.new(620, 600); sizeLimit.Parent = mapPanel
mapPanel.BackgroundColor3 = Color3.fromRGB(15, 18, 28)
mapPanel.Parent = mapOverlay
makeCorner(mapPanel, 16)
makeStroke(mapPanel, Color3.fromRGB(245, 179, 24), 2)

-- Map title
local mapTitle = Instance.new("TextLabel")
mapTitle.Size = UDim2.new(1, -20, 0, 35)
mapTitle.Position = UDim2.fromOffset(10, 8)
mapTitle.BackgroundTransparency = 1
mapTitle.Text = "🌐 THRILLVERSE WORLD MAP"
mapTitle.TextScaled = true
mapTitle.Font = Enum.Font.GothamBold
mapTitle.TextColor3 = Color3.fromRGB(255, 194, 32)
mapTitle.Parent = mapPanel

local mapSub = Instance.new("TextLabel")
mapSub.Size = UDim2.new(1, -20, 0, 18)
mapSub.Position = UDim2.fromOffset(10, 42)
mapSub.BackgroundTransparency = 1
mapSub.Text = "Tap a zone to teleport — ALL FREE"
mapSub.TextScaled = true
mapSub.Font = Enum.Font.Gotham
mapSub.TextColor3 = Color3.fromRGB(140, 140, 150)
mapSub.Parent = mapPanel

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(36, 36)
closeBtn.Position = UDim2.new(1, -44, 0, 8)
closeBtn.Text = "✕"
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 30)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Parent = mapPanel
makeCorner(closeBtn, 18)
closeBtn.Activated:Connect(function()
	mapOverlay.Visible = false
	mapOpen = false
end)

-- Zone cards on the map
local mapCanvas = Instance.new("ScrollingFrame")
mapCanvas.Size = UDim2.new(1, -20, 1, -70)
mapCanvas.Position = UDim2.fromOffset(10, 65)
mapCanvas.BackgroundTransparency = 1
mapCanvas.BorderSizePixel = 0
mapCanvas.ScrollBarThickness = 5
mapCanvas.ScrollingDirection = Enum.ScrollingDirection.Y
mapCanvas.CanvasSize = UDim2.new()
mapCanvas.AutomaticCanvasSize = Enum.AutomaticSize.Y
mapCanvas.Parent = mapPanel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,10)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = mapCanvas

for i, zone in ipairs(WorldData.Zones) do
	local cardH = 140
	local card = Instance.new("TextButton")
	card.Name = zone.id
	card.Size = UDim2.new(1, -8, 0, cardH)
	card.LayoutOrder = i
	card.BackgroundColor3 = Color3.fromRGB(25, 28, 40)
	card.Text = ""
	card.AutoButtonColor = true
	card.Parent = mapCanvas
	makeCorner(card, 12)
	makeStroke(card, zone.color, 2)

	-- Zone icon
	local zIcon = Instance.new("TextLabel")
	zIcon.Size = UDim2.fromOffset(40, 40)
	zIcon.Position = UDim2.fromOffset(10, 10)
	zIcon.BackgroundTransparency = 1
	zIcon.Text = zone.icon
	zIcon.TextScaled = true
	zIcon.Parent = card

	-- Zone name
	local zName = Instance.new("TextLabel")
	zName.Size = UDim2.new(1, -60, 0, 24)
	zName.Position = UDim2.fromOffset(55, 10)
	zName.BackgroundTransparency = 1
	zName.Text = zone.name
	zName.TextScaled = true
	zName.Font = Enum.Font.GothamBold
	zName.TextColor3 = zone.color
	zName.TextXAlignment = Enum.TextXAlignment.Left
	zName.Parent = card

	-- Subtitle
	local zSub = Instance.new("TextLabel")
	zSub.Size = UDim2.new(1, -60, 0, 16)
	zSub.Position = UDim2.fromOffset(55, 34)
	zSub.BackgroundTransparency = 1
	zSub.Text = zone.subtitle
	zSub.TextScaled = true
	zSub.Font = Enum.Font.Gotham
	zSub.TextColor3 = Color3.fromRGB(160, 160, 170)
	zSub.TextXAlignment = Enum.TextXAlignment.Left
	zSub.Parent = card

	-- Description
	local zDesc = Instance.new("TextLabel")
	zDesc.Size = UDim2.new(1, -20, 0, 50)
	zDesc.Position = UDim2.fromOffset(10, 58)
	zDesc.BackgroundTransparency = 1
	zDesc.Text = zone.desc
	zDesc.TextWrapped = true
	zDesc.TextScaled = true
	zDesc.Font = Enum.Font.Gotham
	zDesc.TextColor3 = Color3.fromRGB(140, 140, 150)
	zDesc.TextXAlignment = Enum.TextXAlignment.Left
	zDesc.TextYAlignment = Enum.TextYAlignment.Top
	zDesc.Parent = card

	-- Teleport label
	local zTele = Instance.new("TextLabel")
	zTele.Size = UDim2.new(1, -20, 0, 22)
	zTele.Position = UDim2.fromOffset(10, cardH - 30)
	zTele.BackgroundTransparency = 1
	zTele.Text = "→ TAP TO TELEPORT"
	zTele.TextScaled = true
	zTele.Font = Enum.Font.GothamBold
	zTele.TextColor3 = zone.color
	zTele.Parent = card

	card.Activated:Connect(function()
		TeleportEvt:FireServer(zone.id)
		mapOverlay.Visible = false
		mapOpen = false
	end)
end

--------------------------------------------------------------------------------
-- MAP TOGGLE BUTTON (bottom right)
--------------------------------------------------------------------------------
local mapBtn = Instance.new("TextButton")
mapBtn.Name = "MapToggle"
mapBtn.Size = UDim2.fromOffset(55, 55)
mapBtn.Position = UDim2.new(1, -65, 1, -65)
mapBtn.Text = "🗺️"
mapBtn.TextScaled = true
mapBtn.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
mapBtn.Parent = gui
makeCorner(mapBtn, 27)
makeStroke(mapBtn, Color3.fromRGB(245, 179, 24), 2)

mapBtn.Activated:Connect(function()
	mapOpen = not mapOpen
	mapOverlay.Visible = mapOpen
end)

--------------------------------------------------------------------------------
-- ZONE ENTRY HANDLER
--------------------------------------------------------------------------------
ZoneEntryEvt.OnClientEvent:Connect(function(zoneId, zoneName, subtitle)
	local zone = WorldData.ByID[zoneId]
	if zone then
		showBanner(zone.icon .. "  " .. zone.name, zone.subtitle, zone.icon, zone.color)
	end
end)

--------------------------------------------------------------------------------
-- TRANSITION FADE EFFECT
--------------------------------------------------------------------------------
local fade = Instance.new("Frame")
fade.Name = "TransitionFade"
fade.Size = UDim2.fromScale(1, 1)
fade.BackgroundColor3 = Color3.new(0, 0, 0)
fade.BackgroundTransparency = 1
fade.Visible = false
fade.ZIndex = 100
fade.Parent = gui

local function fadeTransition()
	fade.Visible = true
	fade.BackgroundTransparency = 1
	TweenService:Create(fade, TweenInfo.new(0.3), { BackgroundTransparency = 0 }):Play()
	task.wait(0.4)
	TweenService:Create(fade, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	task.wait(0.6)
	fade.Visible = false
end

-- Trigger fade on teleport
TeleportEvt.OnClientEvent:Connect(function()
	fadeTransition()
end)

--------------------------------------------------------------------------------
-- BRANDING FOOTER
--------------------------------------------------------------------------------
local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(0, 300, 0, 14)
footer.Position = UDim2.new(1, -310, 1, -16)
footer.BackgroundTransparency = 1
footer.Text = "ThrillFusion Group™ — Born in Africa. Built for the World."
footer.TextScaled = true
footer.Font = Enum.Font.Gotham
footer.TextColor3 = Color3.fromRGB(80, 80, 90)
footer.TextXAlignment = Enum.TextXAlignment.Right
footer.Parent = gui

print("XVERSE Map client loaded — press map button to teleport between zones")
