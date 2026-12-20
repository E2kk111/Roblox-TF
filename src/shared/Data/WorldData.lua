--[[
  ThrillVerse™ — World & Zone Definitions
  ThrillFusion Group™ | Born in Africa. Built for the World.

  The XVERSE is the unified metaverse hub connecting all ThrillFusion experiences.
  Every zone is FREE to explore. No purchase gates between worlds.
]]

local WorldData = {}

-- ══════════════════════════════════════════════════════════════════
-- ZONE DEFINITIONS
-- ══════════════════════════════════════════════════════════════════

WorldData.Zones = {
	-- ─── XVERSE HUB (spawn point) ───
	{
		id          = "xverse_hub",
		name        = "XVERSE Plaza",
		subtitle    = "One Platform. All the Thrill.",
		desc        = "The central hub of the ThrillVerse. Portals radiate outward to every world.",
		icon        = "🌐",
		color       = Color3.fromRGB(245, 179, 24),  -- ThrillFusion gold
		origin      = Vector3.new(600, 5, 600),
		radius      = 120,
		groundColor = Color3.fromRGB(35, 38, 48),
		groundMat   = Enum.Material.Marble,
		isHub       = true,
	},

	-- ─── DIRTSTORM XT ARENA ───
	{
		id          = "dirtstorm",
		name        = "Dirtstorm XT Arena",
		subtitle    = "Design Your XT Truck & Race",
		desc        = "Monster truck racing, customization garage, and 24 drawing-book challenges.",
		icon        = "🚛",
		color       = Color3.fromRGB(220, 43, 48),   -- ThrillFusion red
		origin      = Vector3.new(0, 0, 0),
		radius      = 200,
		groundColor = Color3.fromRGB(124, 81, 48),
		groundMat   = Enum.Material.Ground,
		isHub       = false,
	},

	-- ─── THE AKIBULA — OCEAN FESTIVAL ───
	{
		id          = "akibula_ocean",
		name        = "THE AKIBULA",
		subtitle    = "Afro-Caribbean Ocean Festival & Luxury Resort",
		desc        = "Ocean festival, heritage pavilions, wellness cove, adrenaline sea, and Fusion Nights stage.",
		icon        = "🌊",
		color       = Color3.fromRGB(25, 110, 245),
		origin      = Vector3.new(-600, 0, 0),
		radius      = 250,
		groundColor = Color3.fromRGB(30, 90, 160),
		groundMat   = Enum.Material.Sand,
		isHub       = false,
	},

	-- ─── THRILLVERSE CREATURE SANCTUARY ───
	{
		id          = "creature_sanctuary",
		name        = "ThrillVerse Sanctuary",
		subtitle    = "Where Creatures Roam Free",
		desc        = "A wild zone teeming with all 6 creature species. Explore biomes and fill your codex.",
		icon        = "🦎",
		color       = Color3.fromRGB(39, 176, 104),
		origin      = Vector3.new(0, 0, 600),
		radius      = 180,
		groundColor = Color3.fromRGB(45, 100, 55),
		groundMat   = Enum.Material.Grass,
		isHub       = false,
	},

	-- ─── ADRENALINE PEAK — STUNT ZONE ───
	{
		id          = "adrenaline_peak",
		name        = "Adrenaline Peak",
		subtitle    = "Extreme Stunts & Vertical Racing",
		desc        = "Mountain stunt course with vertical ramps, spiral tracks, and gravity-defying jumps.",
		icon        = "⛰️",
		color       = Color3.fromRGB(255, 128, 0),
		origin      = Vector3.new(0, 0, -600),
		radius      = 180,
		groundColor = Color3.fromRGB(90, 75, 60),
		groundMat   = Enum.Material.Slate,
		isHub       = false,
	},

	-- ─── FUSION NIGHTS STAGE ───
	{
		id          = "fusion_nights",
		name        = "Akibula Fusion Nights",
		subtitle    = "Music • Light • Culture",
		desc        = "The concert stage and social gathering space. Neon lights and beats.",
		icon        = "🎵",
		color       = Color3.fromRGB(148, 55, 220),
		origin      = Vector3.new(-400, 0, -400),
		radius      = 100,
		groundColor = Color3.fromRGB(25, 20, 40),
		groundMat   = Enum.Material.Neon,
		isHub       = false,
	},
	{
		id = "edo_quest",
		name = "EDO QUEST",
		subtitle = "Explore the Kingdom. Unlock the Adventure.",
		desc = "Discover fictional artisan, story and nature stations inspired by Edo.",
		icon = "🌿",
		color = Color3.fromRGB(192, 102, 54),
		origin = Vector3.new(1200, 0, 600),
		radius = 100,
		groundColor = Color3.fromRGB(153, 91, 53),
		groundMat = Enum.Material.Ground,
		isHub = false,
	},
}

-- Quick lookup
WorldData.ByID = {}
for _, zone in ipairs(WorldData.Zones) do
	WorldData.ByID[zone.id] = zone
end

-- ══════════════════════════════════════════════════════════════════
-- PORTAL CONNECTIONS (bidirectional)
-- ══════════════════════════════════════════════════════════════════

WorldData.Portals = {
	-- Hub connects to everything
	{ from = "xverse_hub",   to = "dirtstorm",          label = "Enter Dirtstorm XT" },
	{ from = "xverse_hub",   to = "akibula_ocean",      label = "Sail to THE AKIBULA" },
	{ from = "xverse_hub",   to = "creature_sanctuary",  label = "Explore the Sanctuary" },
	{ from = "xverse_hub",   to = "adrenaline_peak",    label = "Climb Adrenaline Peak" },
	{ from = "xverse_hub",   to = "fusion_nights",      label = "Enter Fusion Nights" },

	{ from = "xverse_hub", to = "edo_quest", label = "Discover EDO QUEST" },

	-- Cross-zone connections
	{ from = "akibula_ocean",    to = "fusion_nights",  label = "Walk to Fusion Nights" },
	{ from = "dirtstorm",        to = "adrenaline_peak",label = "Stunt Zone Shortcut" },
	{ from = "creature_sanctuary", to = "akibula_ocean",label = "Ocean Trail" },
}

-- ══════════════════════════════════════════════════════════════════
-- AKIBULA SUB-ZONES (the 6 commercial experiences)
-- ══════════════════════════════════════════════════════════════════

WorldData.AkibulaSections = {
	{
		id      = "xverse_ocean_festival",
		name    = "XVERSE Ocean Festival",
		desc    = "Open-water spectacle with floating stages and light shows.",
		icon    = "🎪",
		color   = Color3.fromRGB(0, 180, 255),
		offset  = Vector3.new(0, 0, -80),
		size    = Vector3.new(80, 2, 60),
	},
	{
		id      = "grand_resort",
		name    = "Grand Resort",
		desc    = "Luxury beachfront with cabanas and ocean views.",
		icon    = "🏨",
		color   = Color3.fromRGB(245, 215, 160),
		offset  = Vector3.new(-90, 0, 0),
		size    = Vector3.new(60, 2, 80),
	},
	{
		id      = "adrenaline_at_sea",
		name    = "Adrenaline at Sea",
		desc    = "Jet ski courses, wave riders, and ocean obstacle challenges.",
		icon    = "🚤",
		color   = Color3.fromRGB(220, 43, 48),
		offset  = Vector3.new(90, 0, 0),
		size    = Vector3.new(60, 2, 70),
	},
	{
		id      = "heritage_54",
		name    = "Heritage 54",
		desc    = "54 pavilions celebrating African and Caribbean nations and cultures.",
		icon    = "🌍",
		color   = Color3.fromRGB(39, 176, 104),
		offset  = Vector3.new(0, 0, 80),
		size    = Vector3.new(100, 2, 50),
	},
	{
		id      = "wellness_cove",
		name    = "Wellness Cove",
		desc    = "Meditation gardens, healing waters, and calm spaces.",
		icon    = "🧘",
		color   = Color3.fromRGB(100, 200, 180),
		offset  = Vector3.new(-60, 0, -60),
		size    = Vector3.new(50, 2, 50),
	},
	{
		id      = "xverse_ocean_arena",
		name    = "XVERSE Ocean Arena",
		desc    = "Competitive ocean racing and water sport tournaments.",
		icon    = "🏟️",
		color   = Color3.fromRGB(255, 194, 32),
		offset  = Vector3.new(60, 0, -60),
		size    = Vector3.new(70, 2, 60),
	},
}

-- ══════════════════════════════════════════════════════════════════
-- BRANDING
-- ══════════════════════════════════════════════════════════════════

WorldData.Brand = {
	ThrillFusion = {
		name     = "ThrillFusion Group",
		tagline  = "Born in Africa. Built for the World.",
		consumer = "One Platform. All the Thrill.",
		colors   = { Color3.fromRGB(19, 19, 24), Color3.fromRGB(220, 43, 48), Color3.fromRGB(245, 179, 24) },
	},
	Akibula = {
		name     = "THE AKIBULA",
		tagline  = "Afro-Caribbean Ocean Festival & Luxury Resort",
		colors   = { Color3.fromRGB(25, 110, 245), Color3.fromRGB(245, 215, 160), Color3.fromRGB(39, 176, 104) },
	},
	XVERSE = {
		name     = "XVERSE",
		tagline  = "The ThrillFusion Digital Universe",
		colors   = { Color3.fromRGB(148, 55, 220), Color3.fromRGB(45, 226, 219), Color3.fromRGB(255, 194, 32) },
	},
}

return WorldData
