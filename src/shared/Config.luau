--!strict
-- Meteor Merge: central configuration (original work, EXP-002).
-- Monetization IDs are filled after the products are created on the Creator Dashboard.

local Config = {}

Config.GAME_NAME = "Meteor Merge"
Config.DATA_VERSION = "v1"

-- Board
Config.BASE_SLOTS = 12
Config.MAX_BOUGHT_SLOTS = 12 -- extra slots purchasable with cash
Config.PASS_EXTRA_SLOTS = 6
Config.SLOT_SPACING = 7
Config.SLOT_COLUMNS = 6

-- Timings
Config.AUTOSAVE_SECONDS = 60
Config.INCOME_TICK = 1
Config.AUTO_MERGE_INTERVAL = 1.5
Config.OFFLINE_CAP_SECONDS = 2 * 60 * 60
Config.OFFLINE_RATE = 0.25

-- Playtime gifts (minutes since join). Every 3rd gift is a free 5-minute 3x boost.
Config.PLAYTIME_GIFTS = { 2, 5, 9, 14, 20, 28, 38, 50, 65 }

-- Tiers: names and colors are original to this project.
Config.TIERS = {
	{ name = "Pebble", color = Color3.fromRGB(150, 140, 130) },
	{ name = "Space Rock", color = Color3.fromRGB(120, 110, 100) },
	{ name = "Boulder", color = Color3.fromRGB(170, 120, 80) },
	{ name = "Ice Chunk", color = Color3.fromRGB(150, 220, 255) },
	{ name = "Frost Comet", color = Color3.fromRGB(90, 180, 255) },
	{ name = "Ember Rock", color = Color3.fromRGB(255, 120, 50) },
	{ name = "Fire Meteor", color = Color3.fromRGB(255, 70, 30) },
	{ name = "Copper Core", color = Color3.fromRGB(210, 130, 70) },
	{ name = "Iron Heart", color = Color3.fromRGB(180, 180, 190) },
	{ name = "Golden Meteor", color = Color3.fromRGB(255, 205, 50) },
	{ name = "Emerald Comet", color = Color3.fromRGB(60, 230, 120) },
	{ name = "Ruby Shard", color = Color3.fromRGB(230, 30, 80) },
	{ name = "Sapphire Orb", color = Color3.fromRGB(40, 80, 255) },
	{ name = "Amethyst Moon", color = Color3.fromRGB(170, 70, 255) },
	{ name = "Plasma Ball", color = Color3.fromRGB(255, 80, 220) },
	{ name = "Toxic Star", color = Color3.fromRGB(150, 255, 40) },
	{ name = "Storm Planet", color = Color3.fromRGB(100, 150, 200) },
	{ name = "Lava Planet", color = Color3.fromRGB(255, 90, 0) },
	{ name = "Crystal Planet", color = Color3.fromRGB(200, 255, 255) },
	{ name = "Ringed Giant", color = Color3.fromRGB(230, 190, 120) },
	{ name = "Red Dwarf", color = Color3.fromRGB(255, 60, 60) },
	{ name = "Yellow Sun", color = Color3.fromRGB(255, 240, 90) },
	{ name = "Blue Giant", color = Color3.fromRGB(110, 170, 255) },
	{ name = "Neutron Star", color = Color3.fromRGB(230, 230, 255) },
	{ name = "Pulsar", color = Color3.fromRGB(0, 255, 230) },
	{ name = "Nebula Heart", color = Color3.fromRGB(255, 120, 255) },
	{ name = "Quasar", color = Color3.fromRGB(255, 255, 255) },
	{ name = "Galaxy Seed", color = Color3.fromRGB(140, 100, 255) },
	{ name = "Spiral Galaxy", color = Color3.fromRGB(180, 140, 255) },
	{ name = "Cosmic Egg", color = Color3.fromRGB(255, 220, 180) },
	{ name = "Void Orb", color = Color3.fromRGB(40, 0, 60) },
	{ name = "Black Hole", color = Color3.fromRGB(10, 10, 10) },
	{ name = "White Hole", color = Color3.fromRGB(250, 250, 250) },
	{ name = "Multiverse Core", color = Color3.fromRGB(255, 0, 170) },
	{ name = "Big Bang", color = Color3.fromRGB(255, 255, 160) },
}
Config.MAX_TIER = #Config.TIERS

-- Codex: each tier ever discovered gives permanent +5% income (survives rebirth)
Config.CODEX_BONUS = 0.05

-- Meteor storm (server-wide event)
Config.STORM_EVERY = 8 * 60
Config.STORM_DURATION = 60
Config.STORM_SPAWN_FACTOR = 0.4

-- Rebirth
Config.REBIRTH_BASE_TIER = 12 -- tier needed for first rebirth (was 15; lowered on Day 4: 0 rebirths in ~2.5 h of real play)
Config.REBIRTH_TIER_STEP = 1 -- each rebirth needs +1 tier
Config.REBIRTH_BONUS = 1.8 -- income x1.8 per rebirth (multiplicative)

-- Monetization (IDs set after creation on Creator Dashboard; 0 = disabled)
Config.GamePasses = {
	DoubleCash = { id = 2118372971, name = "2x Cash", price = 149, desc = "Double all meteor income forever." },
	AutoMerge = { id = 2116465120, name = "Auto Merge", price = 199, desc = "Meteors merge automatically." },
	ExtraSlots = { id = 2117701000, name = "+6 Slots", price = 99, desc = "Six extra slots on your board." },
	VIP = { id = 2118331100, name = "VIP", price = 79, desc = "+25% income, faster spawns and a VIP tag." },
}

Config.Products = {
	CashSmall = { id = 3742572759, name = "Cash Pouch", price = 19, kind = "cash", minutes = 10 },
	CashLarge = { id = 3742572761, name = "Cash Vault", price = 99, kind = "cash", minutes = 90 },
	MeteorShower = { id = 3742572747, name = "Meteor Shower", price = 29, kind = "shower", count = 6 },
	Boost = { id = 3742572698, name = "3x Boost (15 min)", price = 39, kind = "boost", seconds = 15 * 60, mult = 3 },
	SkipRebirth = { id = 3742572755, name = "Lucky Meteor", price = 49, kind = "lucky" },
}

return Config
