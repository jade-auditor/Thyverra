--==============================================================
-- QYRAETH
-- Realm I — Thyverra
-- The Verdant Heavens
--
-- BiomeGenerator
--
-- Determines the environmental biome at a given world position.
-- This system does NOT create trees, creatures, or structures.
-- It only determines what biome a location belongs to.
--==============================================================

local BiomeGenerator = {}

local WorldConfig = require(script.Parent.WorldConfig)



--==============================================================
-- BIOME DEFINITIONS
--==============================================================

BiomeGenerator.Biomes = {

	RAIN_FOREST = {
		Name = "Rainforest",
		DisplayName = "The Verdant Rainforest",

		VegetationDensity = 1.0,
		Moisture = 1.0,

	},

	HIGHLANDS = {
		Name = "Highlands",
		DisplayName = "The Verdant Highlands",

		VegetationDensity = 0.65,
		Moisture = 0.65,

	},

	MOUNTAIN = {
		Name = "Mountain",
		DisplayName = "The Ancient Mountains",

		VegetationDensity = 0.25,
		Moisture = 0.35,

	},

	COAST = {
		Name = "Coast",
		DisplayName = "The Celestial Coast",

		VegetationDensity = 0.45,
		Moisture = 0.85,

	},

	WETLAND = {
		Name = "Wetland",
		DisplayName = "The Enchanted Wetlands",

		VegetationDensity = 0.85,
		Moisture = 1.0,

	},

}


--==============================================================
-- BIOME NOISE
--
-- Moisture and temperature are independent from terrain height.
-- This means two locations at the same elevation can still have
-- completely different environments.
--==============================================================

local function getNoise(x, z, scale, offset)

	return math.noise(
		x * scale + WorldConfig.SEED + offset,
		z * scale + WorldConfig.SEED - offset
	)

end


--==============================================================
-- MOISTURE
--==============================================================

local function getMoisture(x, z)

	local noise = getNoise(
		x,
		z,
		0.0025,
		500
	)

	-- Convert approximately from -1..1 to 0..1

	return (noise + 1) / 2

end


--==============================================================
-- TEMPERATURE
--==============================================================

local function getTemperature(x, z)

	local noise = getNoise(
		x,
		z,
		0.0018,
		900
	)

	return (noise + 1) / 2

end


--==============================================================
-- GET BIOME
--==============================================================

function BiomeGenerator.GetBiome(x, z, height)

	local moisture =
		getMoisture(x, z)

	local temperature =
		getTemperature(x, z)


	--------------------------------------------------------------
	-- COAST
	--------------------------------------------------------------

	if height <= WorldConfig.SEA_LEVEL + 6 then

		return BiomeGenerator.Biomes.COAST

	end


	--------------------------------------------------------------
	-- MOUNTAIN
	--------------------------------------------------------------

	if height >= WorldConfig.SEA_LEVEL + 75 then

		return BiomeGenerator.Biomes.MOUNTAIN

	end


	--------------------------------------------------------------
	-- WETLAND
	--
	-- Low elevation + very high moisture
	--------------------------------------------------------------

	if
		height <= WorldConfig.SEA_LEVEL + 20
		and moisture >= 0.72
	then

		return BiomeGenerator.Biomes.WETLAND

	end


	--------------------------------------------------------------
	-- RAINFOREST
	--
	-- Warm + moist areas become the core environment of Thyverra.
	--------------------------------------------------------------

	if
		moisture >= 0.55
		and temperature >= 0.45
	then

		return BiomeGenerator.Biomes.RAIN_FOREST

	end


	--------------------------------------------------------------
	-- HIGHLANDS
	--------------------------------------------------------------

	if height >= WorldConfig.SEA_LEVEL + 35 then

		return BiomeGenerator.Biomes.HIGHLANDS

	end


	--------------------------------------------------------------
	-- DEFAULT
	--------------------------------------------------------------

	return BiomeGenerator.Biomes.RAIN_FOREST

end


--==============================================================
-- DEBUG INFORMATION
--
-- Useful later for developer tools and debugging.
--==============================================================

function BiomeGenerator.GetBiomeInfo(x, z, height)

	local biome =
		BiomeGenerator.GetBiome(
			x,
			z,
			height
		)

	return {
		Name = biome.Name,
		DisplayName = biome.DisplayName,
		VegetationDensity = biome.VegetationDensity,
		Moisture = biome.Moisture,
	}

end


return BiomeGenerator