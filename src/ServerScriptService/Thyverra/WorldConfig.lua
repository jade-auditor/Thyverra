local WorldConfig = {

	--==================================================
	-- THYVERRA WORLD
	--==================================================

	WORLD_SIZE = 2048,

	-- Vertical bounds
	BOTTOM = -64,
	SEA_LEVEL = 8,
	MAX_HEIGHT = 180,

	-- Terrain resolution
	RESOLUTION = 4,
	CHUNK_SIZE = 128,

	-- Deterministic world seed
	SEED = 731942,


	--==================================================
	-- LARGE LANDSCAPE
	--==================================================

	LARGE_NOISE_SCALE = 0.0025,
	LARGE_NOISE_STRENGTH = 55,

	MEDIUM_NOISE_SCALE = 0.008,
	MEDIUM_NOISE_STRENGTH = 22,

	SMALL_NOISE_SCALE = 0.025,
	SMALL_NOISE_STRENGTH = 7,


	--==================================================
	-- MOUNTAINS
	--==================================================

	MOUNTAIN_SCALE = 0.0018,
	MOUNTAIN_STRENGTH = 95,


	--==================================================
	-- VALLEYS
	--==================================================

	VALLEY_SCALE = 0.003,
	VALLEY_STRENGTH = 35,


	--==================================================
	-- EDGE FALLOFF
	--==================================================

	EDGE_FALLOFF = 0.85,


	--==================================================
	-- WATER
	--==================================================

	WATER_ENABLED = true,

}

return WorldConfig