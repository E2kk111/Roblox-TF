--[[
  XVERSE™ Hub — Central ThrillVerse World Builder
  ThrillFusion Group™ | One Platform. All the Thrill.

  Builds the XVERSE Plaza, portal ring, all connected zones (Akibula, Sanctuary,
  Adrenaline Peak, Fusion Nights), and the teleportation system.

  Dirtstorm XT arena is built by its own server script — this script builds
  everything ELSE and links them together.

  ALL zones are FREE to explore. No purchase gates.
]]

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local World          = game:GetService("Workspace")

local Shared    = ReplicatedStorage:WaitForChild("Shared")
local Data      = require(Shared.Data)
local WorldData = Data.WorldData
local CreatureData = Data.CreatureData
local Config    = Data.GameConfig

--------------------------------------------------------------------------------
-- REMOTES
--------------------------------------------------------------------------------
local Remotes = ReplicatedStorage:FindFirstChild("DirtstormRemotes")
if not Remotes then
	Remotes = Instance.new("Folder"); Remotes.Name = "DirtstormRemotes"; Remotes.Parent = ReplicatedStorage
end

local function getOrCreate(class, name, parent)
	local obj = parent:FindFirstChild(name)
	if not obj then obj = Instance.new(class); obj.Name = name; obj.Parent = parent end
	return obj
end

local TeleportEvt  = getOrCreate("RemoteEvent", "Teleport", Remotes)
local ZoneEntryEvt = getOrCreate("RemoteEvent", "ZoneEntry", Remotes)
local NotifyEvt    = getOrCreate("RemoteEvent", "Notify", Remotes)

--------------------------------------------------------------------------------
-- WORLD ROOT
--------------------------------------------------------------------------------
local worldRoot = World:FindFirstChild("ThrillVerse")
if worldRoot then worldRoot:Destroy() end
worldRoot = Instance.new("Folder"); worldRoot.Name = "ThrillVerse"; worldRoot.Parent = World

local function block(name, size, cf, color, material, parent)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true; p.Parent = parent or worldRoot
	return p
end

local function makeSign(text, subtitle, pos, size, parent)
	local sign = block("Sign_" .. text, size or Vector3.new(40, 8, 2), CFrame.new(pos),
		Color3.fromRGB(19, 19, 24), Enum.Material.Metal, parent)

	local gui = Instance.new("SurfaceGui"); gui.Face = Enum.NormalId.Front; gui.Parent = sign
	local titleL = Instance.new("TextLabel")
	titleL.Size = UDim2.fromScale(1, 0.6); titleL.Position = UDim2.fromScale(0, 0.05)
	titleL.BackgroundTransparency = 1; titleL.Text = text
	titleL.TextScaled = true; titleL.Font = Enum.Font.GothamBold
	titleL.TextColor3 = Color3.fromRGB(255, 194, 32); titleL.Parent = gui

	if subtitle then
		local subL = Instance.new("TextLabel")
		subL.Size = UDim2.fromScale(1, 0.3); subL.Position = UDim2.fromScale(0, 0.65)
		subL.BackgroundTransparency = 1; subL.Text = subtitle
		subL.TextScaled = true; subL.Font = Enum.Font.Gotham
		subL.TextColor3 = Color3.new(1, 1, 1); subL.Parent = gui
	end

	-- Back face too
	local gui2 = Instance.new("SurfaceGui"); gui2.Face = Enum.NormalId.Back; gui2.Parent = sign
	local t2 = titleL:Clone(); t2.Parent = gui2

	return sign
end

--------------------------------------------------------------------------------
-- BUILD XVERSE HUB PLAZA
--------------------------------------------------------------------------------
local hubData = WorldData.ByID["xverse_hub"]
local hubFolder = Instance.new("Folder"); hubFolder.Name = "XversePlaza"; hubFolder.Parent = worldRoot

-- Main platform (circular effect with octagonal parts)
block("HubGround", Vector3.new(240, 3, 240), CFrame.new(hubData.origin + Vector3.new(0, -2, 0)),
	hubData.groundColor, hubData.groundMat, hubFolder)

-- Central monument
local monument = block("Monument", Vector3.new(8, 25, 8),
	CFrame.new(hubData.origin + Vector3.new(0, 12, 0)),
	Color3.fromRGB(245, 179, 24), Enum.Material.Neon, hubFolder)

-- Rotating golden ring around monument
local ring = block("GoldenRing", Vector3.new(20, 1, 20),
	CFrame.new(hubData.origin + Vector3.new(0, 22, 0)),
	Color3.fromRGB(255, 194, 32), Enum.Material.Neon, hubFolder)
ring.Shape = Enum.PartType.Cylinder; ring.Transparency = 0.3

-- Main XVERSE sign
makeSign("XVERSE", "One Platform. All the Thrill.", hubData.origin + Vector3.new(0, 18, -50),
	Vector3.new(50, 10, 2), hubFolder)

-- ThrillFusion branding sign
makeSign("THRILLFUSION GROUP", "Born in Africa. Built for the World.",
	hubData.origin + Vector3.new(0, 12, 50), Vector3.new(44, 7, 2), hubFolder)

-- ─── PORTAL RING ───
-- Portals arranged in a circle around the monument
local portalParts = {}
local hubPortals = {}
for _, portal in ipairs(WorldData.Portals) do
	if portal.from == "xverse_hub" then
		table.insert(hubPortals, portal)
	end
end

for i, portal in ipairs(hubPortals) do
	local zone = WorldData.ByID[portal.to]
	if not zone then continue end

	local angle = (i - 1) * (math.pi * 2 / #hubPortals)
	local dist = 70
	local px = hubData.origin.X + math.cos(angle) * dist
	local pz = hubData.origin.Z + math.sin(angle) * dist
	local pos = Vector3.new(px, hubData.origin.Y + 8, pz)

	-- Portal arch
	local arch = block("Portal_" .. zone.id, Vector3.new(16, 16, 3),
		CFrame.new(pos) * CFrame.Angles(0, -angle + math.pi / 2, 0),
		zone.color, Enum.Material.Neon, hubFolder)
	arch.Transparency = 0.4; arch.CanCollide = false
	arch:SetAttribute("TargetZone", zone.id)

	-- Portal label
	local pGui = Instance.new("SurfaceGui"); pGui.Face = Enum.NormalId.Front; pGui.Parent = arch
	local pTitle = Instance.new("TextLabel")
	pTitle.Size = UDim2.fromScale(1, 0.4); pTitle.Position = UDim2.fromScale(0, 0.05)
	pTitle.BackgroundTransparency = 1; pTitle.Text = zone.icon .. " " .. zone.name
	pTitle.TextScaled = true; pTitle.Font = Enum.Font.GothamBold
	pTitle.TextColor3 = Color3.new(1, 1, 1); pTitle.Parent = pGui

	local pLabel = Instance.new("TextLabel")
	pLabel.Size = UDim2.fromScale(1, 0.25); pLabel.Position = UDim2.fromScale(0, 0.45)
	pLabel.BackgroundTransparency = 1; pLabel.Text = portal.label
	pLabel.TextScaled = true; pLabel.Font = Enum.Font.Gotham
	pLabel.TextColor3 = Color3.fromRGB(200, 200, 210); pLabel.Parent = pGui

	-- Ground pad
	block("Pad_" .. zone.id, Vector3.new(18, 0.5, 18),
		CFrame.new(px, hubData.origin.Y - 0.5, pz), zone.color, Enum.Material.Neon, hubFolder)

	portalParts[zone.id] = { part = arch, position = pos, zone = zone }
end

-- Decorative pillars
for i = 1, 12 do
	local angle = (i - 1) * (math.pi * 2 / 12)
	local px = hubData.origin.X + math.cos(angle) * 100
	local pz = hubData.origin.Z + math.sin(angle) * 100
	block("Pillar" .. i, Vector3.new(3, 15, 3), CFrame.new(px, hubData.origin.Y + 6, pz),
		Color3.fromRGB(50, 55, 70), Enum.Material.Marble, hubFolder)
end

--------------------------------------------------------------------------------
-- BUILD THE AKIBULA OCEAN ZONE
--------------------------------------------------------------------------------
local akibulaData = WorldData.ByID["akibula_ocean"]
local akibulaFolder = Instance.new("Folder"); akibulaFolder.Name = "Akibula"; akibulaFolder.Parent = worldRoot

-- Ocean floor
block("OceanFloor", Vector3.new(500, 2, 500),
	CFrame.new(akibulaData.origin + Vector3.new(0, -3, 0)),
	Color3.fromRGB(20, 70, 140), Enum.Material.Glass, akibulaFolder)

-- Beach / sand ring
block("Beach", Vector3.new(400, 1, 400),
	CFrame.new(akibulaData.origin + Vector3.new(0, -1.5, 0)),
	Color3.fromRGB(230, 210, 170), Enum.Material.Sand, akibulaFolder)

-- Main AKIBULA sign
makeSign("THE AKIBULA", "Afro-Caribbean Ocean Festival & Luxury Resort",
	akibulaData.origin + Vector3.new(0, 15, -120), Vector3.new(55, 10, 2), akibulaFolder)

-- Build each Akibula section
for _, section in ipairs(WorldData.AkibulaSections) do
	local sPos = akibulaData.origin + section.offset

	-- Section platform
	local platform = block(section.id, section.size, CFrame.new(sPos),
		section.color, Enum.Material.SmoothPlastic, akibulaFolder)
	platform.Transparency = 0.15

	-- Section sign
	makeSign(section.icon .. " " .. section.name, section.desc,
		sPos + Vector3.new(0, 8, 0), Vector3.new(section.size.X * 0.8, 5, 1.5), akibulaFolder)

	-- Section-specific decorations
	if section.id == "heritage_54" then
		-- 54 small pavilion pillars representing African/Caribbean nations
		for p = 1, 27 do
			local col = (p - 1) % 9
			local row = math.floor((p - 1) / 9)
			local px = sPos.X - 36 + col * 9
			local pz = sPos.Z - 15 + row * 15
			local hue = (p - 1) / 54
			block("Pavilion" .. p, Vector3.new(3, 6, 3), CFrame.new(px, sPos.Y + 3, pz),
				Color3.fromHSV(hue, 0.7, 0.85), Enum.Material.Wood, akibulaFolder)
		end
		-- Second row of 27
		for p = 28, 54 do
			local col = (p - 28) % 9
			local row = math.floor((p - 28) / 9) + 3
			local px = sPos.X - 36 + col * 9
			local pz = sPos.Z - 15 + row * 15
			local hue = (p - 1) / 54
			block("Pavilion" .. p, Vector3.new(3, 6, 3), CFrame.new(px, sPos.Y + 3, pz),
				Color3.fromHSV(hue, 0.7, 0.85), Enum.Material.Wood, akibulaFolder)
		end

	elseif section.id == "xverse_ocean_festival" then
		-- Floating stage platforms
		for s = 1, 3 do
			block("Stage" .. s, Vector3.new(15, 1, 15),
				CFrame.new(sPos + Vector3.new(-20 + s * 15, 1, 0)),
				Color3.fromRGB(200, 180, 255), Enum.Material.Neon, akibulaFolder)
		end

	elseif section.id == "adrenaline_at_sea" then
		-- Wave rider ramps
		for w = 1, 4 do
			block("WaveRamp" .. w, Vector3.new(8, 1, 12),
				CFrame.new(sPos + Vector3.new(-15 + w * 10, 1, 0)) *
				CFrame.Angles(math.rad(-20), 0, 0),
				Color3.fromRGB(255, 100, 50), Enum.Material.SmoothPlastic, akibulaFolder)
		end

	elseif section.id == "wellness_cove" then
		-- Meditation circles
		for m = 1, 5 do
			local ma = (m - 1) * (math.pi * 2 / 5)
			block("MeditationPad" .. m, Vector3.new(6, 0.3, 6),
				CFrame.new(sPos + Vector3.new(math.cos(ma) * 15, 0.5, math.sin(ma) * 15)),
				Color3.fromRGB(150, 220, 200), Enum.Material.Marble, akibulaFolder)
		end
		-- Central fountain
		block("Fountain", Vector3.new(8, 4, 8), CFrame.new(sPos + Vector3.new(0, 2, 0)),
			Color3.fromRGB(100, 200, 220), Enum.Material.Glass, akibulaFolder)

	elseif section.id == "grand_resort" then
		-- Main building
		block("ResortMain", Vector3.new(40, 12, 20), CFrame.new(sPos + Vector3.new(0, 6, -15)),
			Color3.fromRGB(240, 230, 210), Enum.Material.Marble, akibulaFolder)
		-- Cabanas
		for c = 1, 6 do
			block("Cabana" .. c, Vector3.new(5, 4, 5),
				CFrame.new(sPos + Vector3.new(-18 + c * 6, 2, 15)),
				Color3.fromRGB(200, 180, 140), Enum.Material.Wood, akibulaFolder)
		end

	elseif section.id == "xverse_ocean_arena" then
		-- Arena walls (oval)
		for a = 1, 8 do
			local aa = (a - 1) * (math.pi * 2 / 8)
			block("ArenaWall" .. a, Vector3.new(12, 6, 2),
				CFrame.new(sPos + Vector3.new(math.cos(aa) * 28, 3, math.sin(aa) * 28)) *
				CFrame.Angles(0, -aa, 0),
				Color3.fromRGB(255, 194, 32), Enum.Material.Metal, akibulaFolder)
		end
	end
end

-- Return portal (Akibula → Hub)
local returnPos = akibulaData.origin + Vector3.new(0, 8, 120)
local returnPortal = block("Portal_xverse_hub", Vector3.new(14, 14, 3),
	CFrame.new(returnPos), Color3.fromRGB(245, 179, 24), Enum.Material.Neon, akibulaFolder)
returnPortal.Transparency = 0.4; returnPortal.CanCollide = false
returnPortal:SetAttribute("TargetZone", "xverse_hub")
makeSign("← XVERSE HUB", "Return to Plaza", returnPos + Vector3.new(0, 10, 0),
	Vector3.new(20, 4, 1.5), akibulaFolder)

--------------------------------------------------------------------------------
-- BUILD CREATURE SANCTUARY
--------------------------------------------------------------------------------
local sanctData = WorldData.ByID["creature_sanctuary"]
local sanctFolder = Instance.new("Folder"); sanctFolder.Name = "Sanctuary"; sanctFolder.Parent = worldRoot

-- Lush ground
block("SanctuaryGround", Vector3.new(360, 2, 360),
	CFrame.new(sanctData.origin + Vector3.new(0, -2, 0)),
	sanctData.groundColor, sanctData.groundMat, sanctFolder)

makeSign("THRILLVERSE SANCTUARY", "Where Creatures Roam Free",
	sanctData.origin + Vector3.new(0, 12, -100), Vector3.new(42, 8, 2), sanctFolder)

-- Biome zones for each creature habitat
local biomes = {
	{ name = "MudFlats",   offset = Vector3.new(-50, 0, -40), size = Vector3.new(60, 1, 50), color = Color3.fromRGB(100, 70, 40), mat = Enum.Material.Mud },
	{ name = "CrystalRidge", offset = Vector3.new(50, 0, -40),  size = Vector3.new(60, 1, 50), color = Color3.fromRGB(80, 90, 110), mat = Enum.Material.Slate },
	{ name = "DeepGrove",  offset = Vector3.new(-50, 0, 40),  size = Vector3.new(60, 1, 50), color = Color3.fromRGB(30, 80, 45), mat = Enum.Material.LeafyGrass },
	{ name = "DustBowl",   offset = Vector3.new(50, 0, 40),   size = Vector3.new(60, 1, 50), color = Color3.fromRGB(180, 160, 120), mat = Enum.Material.Sand },
	{ name = "FireRing",   offset = Vector3.new(0, 0, 0),     size = Vector3.new(40, 1, 40), color = Color3.fromRGB(160, 50, 30), mat = Enum.Material.CrackedLava },
}

for _, biome in ipairs(biomes) do
	block(biome.name, biome.size, CFrame.new(sanctData.origin + biome.offset),
		biome.color, biome.mat, sanctFolder)
end

-- Spawn creatures in sanctuary (extra population)
for _, species in ipairs(CreatureData.Species) do
	local rules = CreatureData.SpawnRules[species.rarity]
	for c = 1, rules.maxActive * 2 do
		local angle = math.random() * math.pi * 2
		local dist = math.random(10, 80)
		local cpos = sanctData.origin + Vector3.new(math.cos(angle) * dist, 2, math.sin(angle) * dist)
		local creature = block("SanctCreature_" .. species.id .. "_" .. c, species.size,
			CFrame.new(cpos), species.color, Enum.Material.Neon, sanctFolder)
		creature.Transparency = 0.3; creature.CanCollide = false
		creature:SetAttribute("SpeciesId", species.id)
	end
end

-- Return portal
local sanctReturn = sanctData.origin + Vector3.new(0, 8, 100)
local srPortal = block("Portal_xverse_hub", Vector3.new(14, 14, 3),
	CFrame.new(sanctReturn), Color3.fromRGB(245, 179, 24), Enum.Material.Neon, sanctFolder)
srPortal.Transparency = 0.4; srPortal.CanCollide = false
srPortal:SetAttribute("TargetZone", "xverse_hub")

--------------------------------------------------------------------------------
-- BUILD ADRENALINE PEAK
--------------------------------------------------------------------------------
local peakData = WorldData.ByID["adrenaline_peak"]
local peakFolder = Instance.new("Folder"); peakFolder.Name = "AdrenalinePeak"; peakFolder.Parent = worldRoot

-- Rocky terrain
block("PeakGround", Vector3.new(360, 2, 360),
	CFrame.new(peakData.origin + Vector3.new(0, -2, 0)),
	peakData.groundColor, peakData.groundMat, peakFolder)

makeSign("ADRENALINE PEAK", "Extreme Stunts & Vertical Racing",
	peakData.origin + Vector3.new(0, 20, -90), Vector3.new(40, 8, 2), peakFolder)

-- Mountain (central elevated platform)
block("Mountain", Vector3.new(60, 30, 60),
	CFrame.new(peakData.origin + Vector3.new(0, 13, 0)),
	Color3.fromRGB(80, 70, 60), Enum.Material.Rock, peakFolder)

-- Spiral ramp up the mountain
for r = 1, 12 do
	local angle = (r - 1) * (math.pi * 2 / 6)
	local height = r * 3
	local dist = 35 + (12 - r) * 1.5
	block("SpiralRamp" .. r, Vector3.new(14, 1, 8),
		CFrame.new(peakData.origin + Vector3.new(
			math.cos(angle) * dist, height, math.sin(angle) * dist
		)) * CFrame.Angles(math.rad(-10), -angle, 0),
		Color3.fromRGB(180, 100, 40), Enum.Material.Wood, peakFolder)
end

-- Launch ramp at the top
block("LaunchRamp", Vector3.new(16, 2, 20),
	CFrame.new(peakData.origin + Vector3.new(0, 30, -20)) * CFrame.Angles(math.rad(-30), 0, 0),
	Color3.fromRGB(255, 128, 0), Enum.Material.Metal, peakFolder)

-- Landing zone
block("LandingPad", Vector3.new(30, 1, 30),
	CFrame.new(peakData.origin + Vector3.new(0, 1, -60)),
	Color3.fromRGB(39, 176, 104), Enum.Material.Fabric, peakFolder)

-- Return portal
local peakReturn = peakData.origin + Vector3.new(0, 8, 90)
local prPortal = block("Portal_xverse_hub", Vector3.new(14, 14, 3),
	CFrame.new(peakReturn), Color3.fromRGB(245, 179, 24), Enum.Material.Neon, peakFolder)
prPortal.Transparency = 0.4; prPortal.CanCollide = false
prPortal:SetAttribute("TargetZone", "xverse_hub")

--------------------------------------------------------------------------------
-- BUILD FUSION NIGHTS STAGE
--------------------------------------------------------------------------------
local fusionData = WorldData.ByID["fusion_nights"]
local fusionFolder = Instance.new("Folder"); fusionFolder.Name = "FusionNights"; fusionFolder.Parent = worldRoot

-- Dark dance floor
block("DanceFloor", Vector3.new(200, 1, 200),
	CFrame.new(fusionData.origin + Vector3.new(0, -1, 0)),
	fusionData.groundColor, Enum.Material.Neon, fusionFolder)

makeSign("AKIBULA FUSION NIGHTS", "Music · Light · Culture",
	fusionData.origin + Vector3.new(0, 18, -50), Vector3.new(44, 8, 2), fusionFolder)

-- Main stage
block("MainStage", Vector3.new(40, 3, 20),
	CFrame.new(fusionData.origin + Vector3.new(0, 1.5, -30)),
	Color3.fromRGB(50, 20, 70), Enum.Material.SmoothPlastic, fusionFolder)

-- Stage backdrop
block("Backdrop", Vector3.new(44, 20, 2),
	CFrame.new(fusionData.origin + Vector3.new(0, 10, -41)),
	Color3.fromRGB(30, 15, 50), Enum.Material.Metal, fusionFolder)

-- Neon light towers
local neonColors = {
	Color3.fromRGB(255, 50, 100), Color3.fromRGB(50, 200, 255),
	Color3.fromRGB(255, 200, 50),  Color3.fromRGB(150, 50, 255),
	Color3.fromRGB(50, 255, 150),  Color3.fromRGB(255, 100, 50),
}
for i = 1, 6 do
	local angle = (i - 1) * (math.pi * 2 / 6)
	local lx = fusionData.origin.X + math.cos(angle) * 50
	local lz = fusionData.origin.Z + math.sin(angle) * 50
	local tower = block("NeonTower" .. i, Vector3.new(2, 18, 2),
		CFrame.new(lx, fusionData.origin.Y + 8, lz),
		neonColors[i], Enum.Material.Neon, fusionFolder)
	tower.Transparency = 0.2
end

-- DJ booth
block("DJBooth", Vector3.new(8, 4, 6),
	CFrame.new(fusionData.origin + Vector3.new(0, 4, -30)),
	Color3.fromRGB(80, 40, 120), Enum.Material.SmoothPlastic, fusionFolder)

-- Speaker stacks
for _, x in ipairs({-18, 18}) do
	block("Speaker", Vector3.new(5, 8, 4),
		CFrame.new(fusionData.origin + Vector3.new(x, 4, -35)),
		Color3.fromRGB(25, 25, 30), Enum.Material.Metal, fusionFolder)
end

-- Return portal
local fusionReturn = fusionData.origin + Vector3.new(0, 8, 60)
local frPortal = block("Portal_xverse_hub", Vector3.new(14, 14, 3),
	CFrame.new(fusionReturn), Color3.fromRGB(245, 179, 24), Enum.Material.Neon, fusionFolder)
frPortal.Transparency = 0.4; frPortal.CanCollide = false
frPortal:SetAttribute("TargetZone", "xverse_hub")

--------------------------------------------------------------------------------
-- EDO QUEST: fictional heritage discovery village (not a replica of a real site)
--------------------------------------------------------------------------------
local edoData = WorldData.ByID.edo_quest
local edoFolder = Instance.new("Folder"); edoFolder.Name = "EdoQuest"; edoFolder.Parent = worldRoot
local eo = edoData.origin
local clay = Color3.fromRGB(166, 89, 52)
local gold = Color3.fromRGB(245, 179, 24)
local green = Color3.fromRGB(52, 115, 71)
block("VillageGround", Vector3.new(200, 2, 200), CFrame.new(eo + Vector3.new(0,-1,0)), clay, Enum.Material.Ground, edoFolder)
block("DiscoveryPath", Vector3.new(12, .2, 160), CFrame.new(eo + Vector3.new(0,.1,0)), Color3.fromRGB(218,177,120), Enum.Material.Sand, edoFolder)
makeSign("EDO QUEST", "Explore the Kingdom. Unlock the Adventure.", eo + Vector3.new(0,10,-65), Vector3.new(48,8,2), edoFolder)
local stations = {
	{id="craft", name="Artisan Workshop", desc="Imagine a pattern for your own artwork.", offset=Vector3.new(-48,0,-32), color=gold},
	{id="story", name="Story Courtyard", desc="Create a story about a welcoming community.", offset=Vector3.new(48,0,-32), color=clay},
	{id="nature", name="Nature Discovery", desc="Discover an original fictional wildlife companion.", offset=Vector3.new(0,0,47), color=green},
}
local discovered = {}
for _, station in ipairs(stations) do
	local pos = eo + station.offset
	block("Pavilion_"..station.id, Vector3.new(28,1,24), CFrame.new(pos+Vector3.new(0,.5,0)), station.color, Enum.Material.SmoothPlastic, edoFolder)
	for _, x in ipairs({-12,12}) do
		for _, z in ipairs({-10,10}) do
			block("Post_"..station.id, Vector3.new(2,10,2), CFrame.new(pos+Vector3.new(x,5,z)), clay, Enum.Material.Wood, edoFolder)
		end
	end
	block("Roof_"..station.id, Vector3.new(30,1.5,26), CFrame.new(pos+Vector3.new(0,10,0)), station.color, Enum.Material.Wood, edoFolder)
	local sign = makeSign(station.name, station.desc, pos+Vector3.new(0,6,-7), Vector3.new(22,5,1), edoFolder)
	sign.CanCollide = false
	local token = block("Discovery_"..station.id, Vector3.new(3,3,3), CFrame.new(pos+Vector3.new(0,2,0)), station.color, Enum.Material.Neon, edoFolder)
	token.Shape=Enum.PartType.Ball; token.CanCollide=false
	local prompt=Instance.new("ProximityPrompt")
	prompt.ActionText="Discover"; prompt.ObjectText=station.name
	prompt.MaxActivationDistance=12; prompt.HoldDuration=.4; prompt.Parent=token
	prompt.Triggered:Connect(function(player)
		local character=player.Character
		local hrp=character and character:FindFirstChild("HumanoidRootPart")
		local humanoid=character and character:FindFirstChildOfClass("Humanoid")
		if not hrp or not humanoid or humanoid.Health<=0 or (hrp.Position-token.Position).Magnitude>14 then return end
		local progress=discovered[player] or {}
		discovered[player]=progress
		if progress[station.id] then return end
		progress[station.id]=true
		local count=0
		for _ in pairs(progress) do count+=1 end
		player:SetAttribute("EdoDiscoveries",count)
		if count==#stations then
			player:SetAttribute("EdoExplorer",true)
			NotifyEvt:FireClient(player,"EDO Explorer: all three discoveries complete!")
		else
			NotifyEvt:FireClient(player,station.name.." discovered ("..count.."/3)")
		end
	end)
end
Players.PlayerRemoving:Connect(function(player) discovered[player]=nil end)
local edoReturn=block("Portal_xverse_hub",Vector3.new(14,14,3),CFrame.new(eo+Vector3.new(0,7,77)),gold,Enum.Material.Neon,edoFolder)
edoReturn.Transparency=.4; edoReturn.CanCollide=false; edoReturn:SetAttribute("TargetZone","xverse_hub")
makeSign("Return to XVERSE","Free travel",eo+Vector3.new(0,13,77),Vector3.new(18,4,1),edoFolder)

--------------------------------------------------------------------------------
-- TELEPORTATION SYSTEM
--------------------------------------------------------------------------------
local playerZones = {} -- track which zone each player is in
local lastTeleport = {}

local function teleportPlayer(player, targetZoneId)
	local zone = WorldData.ByID[targetZoneId]
	if not zone then return end
	if os.clock() - (lastTeleport[player] or -10) < 1 then return end
	lastTeleport[player] = os.clock()

	local character = player.Character
	if not character then return end
	local humanoidRP = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRP then return end

	-- Teleport to zone origin + small offset so they don't land inside portal
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	if humanoid.SeatPart then
		humanoid.Sit = false
		task.wait(.1)
		if player.Character ~= character or humanoid.SeatPart then return end
	end
	local targetPos = zone.origin + Vector3.new(0, 5, 20)
	if targetZoneId == "dirtstorm" then targetPos = Vector3.new(-100,5,58) end
	humanoidRP.CFrame = CFrame.new(targetPos)

	playerZones[player] = targetZoneId
	ZoneEntryEvt:FireClient(player, targetZoneId, zone.name, zone.subtitle)
	NotifyEvt:FireClient(player, zone.icon .. " Welcome to " .. zone.name)
end

-- Portal proximity detection
RunService.Heartbeat:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if not character then continue end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if not hrp then continue end
		local pos = hrp.Position

		-- Check all portal parts in the world
		for _, folder in ipairs(worldRoot:GetChildren()) do
			if not folder:IsA("Folder") then continue end
			for _, part in ipairs(folder:GetChildren()) do
				if part:IsA("BasePart") and part:GetAttribute("TargetZone") then
					if (pos - part.Position).Magnitude < 10 then
						local target = part:GetAttribute("TargetZone")
						local currentZone = playerZones[player]
						if currentZone ~= target then
							teleportPlayer(player, target)
						end
					end
				end
			end
		end
	end
end)

-- Also check the Dirtstorm arena portals
local dirtstormRoot = World:FindFirstChild("DirtstormXT")
if dirtstormRoot then
	local portals = dirtstormRoot:FindFirstChild("Portals")
	if portals then
		-- Link Dirtstorm portals to hub
		for _, portal in ipairs(portals:GetChildren()) do
			portal:SetAttribute("TargetZone", "xverse_hub")
		end
	end
end

-- Spawn players at hub
Players.PlayerAdded:Connect(function(player)
	playerZones[player] = "xverse_hub"

	player.CharacterAdded:Connect(function(character)
		-- Slight delay for character to fully load
		task.wait(1)
		if playerZones[player] == "xverse_hub" then
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = CFrame.new(hubData.origin + Vector3.new(0, 5, 30))
			end
		end
		ZoneEntryEvt:FireClient(player, "xverse_hub", hubData.name, hubData.subtitle)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	playerZones[player] = nil
	lastTeleport[player] = nil
end)

-- Client-initiated teleport (from zone map UI)
TeleportEvt.OnServerEvent:Connect(function(player, targetZoneId)
	if typeof(targetZoneId) ~= "string" then return end
	if not WorldData.ByID[targetZoneId] then return end
	teleportPlayer(player, targetZoneId)
end)

--------------------------------------------------------------------------------
-- AMBIENT ANIMATIONS
--------------------------------------------------------------------------------

-- Rotate the golden ring on the monument
task.spawn(function()
	local t = 0
	while true do
		t += RunService.Heartbeat:Wait()
		if ring and ring.Parent then
			ring.CFrame = CFrame.new(hubData.origin + Vector3.new(0, 22 + math.sin(t) * 2, 0)) *
				CFrame.Angles(0, t * 0.5, math.rad(15))
		end
	end
end)

--------------------------------------------------------------------------------
print("XVERSE ThrillVerse v1.0 loaded | ThrillFusion Group")
print("  Zones: XVERSE Hub, Dirtstorm XT, THE AKIBULA, Sanctuary, Adrenaline Peak, Fusion Nights, EDO QUEST")
print("  Akibula sections: Ocean Festival, Grand Resort, Adrenaline at Sea, Heritage 54, Wellness Cove, Ocean Arena")
print("  Portal system: 6 hub portals + 3 cross-zone links + return portals")
print("  ALL zones FREE to explore — no purchase gates")
