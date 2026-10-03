--==============================================================
-- QYRAETH
-- Realm I — Thyverra
-- The Verdant Heavens
--
-- TerrainGenerator
--
-- Procedural voxel terrain system.
-- Uses Roblox's 4x4x4 terrain voxels with partial occupancy
-- instead of stacking rectangular FillBlock columns.
--==============================================================

local TerrainGenerator = {}

local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain

local WorldConfig = require(script.Parent.WorldConfig)
local BiomeGenerator = require(script.Parent.BiomeGenerator)



--==============================================================
-- CONSTANTS
--==============================================================

local RESOLUTION = WorldConfig.RESOLUTION
local CHUNK_SIZE = WorldConfig.CHUNK_SIZE


--==============================================================
-- UTILITY
--==============================================================

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end


local function smoothstep(value)
	value = clamp(value, 0, 1)

	return value * value * (3 - 2 * value)
end


--==============================================================
-- DETERMINISTIC NOISE
--==============================================================

local function noise2D(x, z, scale, seedOffset)

	return math.noise(
		x * scale + WorldConfig.SEED + seedOffset,
		z * scale + WorldConfig.SEED - seedOffset
	)

end


--==============================================================
-- WORLD EDGE
--
-- Uses radial distance instead of treating the realm as a
-- square. This creates a more natural island/realm boundary.
--==============================================================

local function getEdgeFactor(x, z)

	local halfSize = WorldConfig.WORLD_SIZE / 2

	local normalizedX = x / halfSize
	local normalizedZ = z / halfSize

	local radialDistance =
		math.sqrt(
			normalizedX * normalizedX
			+
			normalizedZ * normalizedZ
		)

	local edgeStart =
		1 - WorldConfig.EDGE_FALLOFF

	if radialDistance <= edgeStart then
		return 0
	end

	local factor =
		(radialDistance - edgeStart)
		/ WorldConfig.EDGE_FALLOFF

	return smoothstep(factor)

end


--==============================================================
-- TERRAIN HEIGHT
--==============================================================

function TerrainGenerator.GetHeight(x, z)

	--------------------------------------------------------------
	-- Large continental shape
	--------------------------------------------------------------

	local largeNoise =
		noise2D(
			x,
			z,
			WorldConfig.LARGE_NOISE_SCALE,
			17
		)

	local largeHeight =
		largeNoise
		* WorldConfig.LARGE_NOISE_STRENGTH


	--------------------------------------------------------------
	-- Medium terrain
	--------------------------------------------------------------

	local mediumNoise =
		noise2D(
			x,
			z,
			WorldConfig.MEDIUM_NOISE_SCALE,
			43
		)

	local mediumHeight =
		mediumNoise
		* WorldConfig.MEDIUM_NOISE_STRENGTH


	--------------------------------------------------------------
	-- Small terrain detail
	--------------------------------------------------------------

	local smallNoise =
		noise2D(
			x,
			z,
			WorldConfig.SMALL_NOISE_SCALE,
			89
		)

	local smallHeight =
		smallNoise
		* WorldConfig.SMALL_NOISE_STRENGTH


	--------------------------------------------------------------
	-- Mountain system
	--------------------------------------------------------------

	local mountainNoise =
		noise2D(
			x,
			z,
			WorldConfig.MOUNTAIN_SCALE,
			137
		)

	local mountainMask =
		smoothstep(
			(mountainNoise - 0.05) / 0.45
		)

	local mountainHeight =
		mountainMask
		* WorldConfig.MOUNTAIN_STRENGTH


	--------------------------------------------------------------
	-- Valley system
	--------------------------------------------------------------

	local valleyNoise =
		noise2D(
			x,
			z,
			WorldConfig.VALLEY_SCALE,
			211
		)

	local valleyMask =
		smoothstep(
			(valleyNoise + 0.15) / 0.6
		)

	local valleyHeight =
		valleyMask
		* WorldConfig.VALLEY_STRENGTH


	--------------------------------------------------------------
	-- Combine
	--------------------------------------------------------------

	local height =
		WorldConfig.SEA_LEVEL
		+
		largeHeight
		+
		mediumHeight
		+
		smallHeight
		+
		mountainHeight
	-
		valleyHeight


	--------------------------------------------------------------
	-- Natural realm boundary
	--------------------------------------------------------------

	local edgeFactor =
		getEdgeFactor(x, z)

	height =
		height
		*
		(1 - edgeFactor)


	--------------------------------------------------------------
	-- Final bounds
	--------------------------------------------------------------

	height =
		clamp(
			height,

			WorldConfig.BOTTOM
			+ RESOLUTION,

			WorldConfig.MAX_HEIGHT
		)


	return height

end


--==============================================================
-- MATERIAL SYSTEM
--==============================================================

local function getSurfaceMaterial(height, x, z)

	--------------------------------------------------------------
	-- Determine the biome at this location
	--------------------------------------------------------------

	local biome =
		BiomeGenerator.GetBiome(
			x,
			z,
			height
		)


	--------------------------------------------------------------
	-- Coast
	--------------------------------------------------------------

	if biome == BiomeGenerator.Biomes.COAST then

		return Enum.Material.Sand

	end


	--------------------------------------------------------------
	-- Mountain
	--------------------------------------------------------------

	if biome == BiomeGenerator.Biomes.MOUNTAIN then

		return Enum.Material.Rock

	end


	--------------------------------------------------------------
	-- Rainforest
	--
	-- Temporary visual representation of the Rainforest biome.
	-- We will build the actual vegetation system later.
	--------------------------------------------------------------

	if biome == BiomeGenerator.Biomes.RAIN_FOREST then

		return Enum.Material.Grass

	end


	--------------------------------------------------------------
	-- Wetland
	--------------------------------------------------------------

	if biome == BiomeGenerator.Biomes.WETLAND then

		return Enum.Material.Mud

	end


	--------------------------------------------------------------
	-- Highlands
	--------------------------------------------------------------

	if biome == BiomeGenerator.Biomes.HIGHLANDS then

		return Enum.Material.Grass

	end


	--------------------------------------------------------------
	-- Fallback
	--------------------------------------------------------------

	return Enum.Material.Grass

end


local function getDeepMaterial()

	return Enum.Material.Rock

end


--==============================================================
-- CREATE CHUNK VOXELS
--==============================================================

local function generateChunk(
	chunkMinX,
	chunkMinZ
)

	local chunkMaxX =
		chunkMinX + CHUNK_SIZE

	local chunkMaxZ =
		chunkMinZ + CHUNK_SIZE


	local bottom =
		WorldConfig.BOTTOM

	local top =
		WorldConfig.MAX_HEIGHT


	local verticalSize =
		top - bottom


	local sizeX =
		CHUNK_SIZE / RESOLUTION

	local sizeY =
		verticalSize / RESOLUTION

	local sizeZ =
		CHUNK_SIZE / RESOLUTION


	--------------------------------------------------------------
	-- 3D voxel arrays
	--------------------------------------------------------------

	local materials = {}
	local occupancy = {}
	local waterOccupancy = {}


	--------------------------------------------------------------
	-- Generate X
	--------------------------------------------------------------

	for ix = 1, sizeX do

		materials[ix] = {}
		occupancy[ix] = {}
		waterOccupancy[ix] = {}


		local worldX =
			chunkMinX
			+
			(ix - 0.5)
			* RESOLUTION


		----------------------------------------------------------
		-- Generate Y
		----------------------------------------------------------

		for iy = 1, sizeY do

			materials[ix][iy] = {}
			occupancy[ix][iy] = {}
			waterOccupancy[ix][iy] = {}


			local cellBottom =
				bottom
				+
				(iy - 1)
				* RESOLUTION

			local cellTop =
				cellBottom
				+
				RESOLUTION


			------------------------------------------------------
			-- Generate Z
			------------------------------------------------------

			for iz = 1, sizeZ do

				local worldZ =
					chunkMinZ
					+
					(iz - 0.5)
					* RESOLUTION


				--------------------------------------------------
				-- Terrain height at this X/Z location
				--------------------------------------------------

				local height =
					TerrainGenerator.GetHeight(
						worldX,
						worldZ
					)


				--------------------------------------------------
				-- SOLID OCCUPANCY
				--
				-- 0 = air
				-- 1 = completely solid
				--------------------------------------------------

				local solidOccupancy =
					clamp(
						(height - cellBottom)
						/ RESOLUTION,

						0,

						1
					)


				--------------------------------------------------
				-- MATERIAL
				--------------------------------------------------

				local material =
					Enum.Material.Air


				if solidOccupancy > 0 then

					-- The uppermost voxel gets the surface
					-- material. Deeper voxels become rock.

					if cellTop >= height - RESOLUTION then

						material =
							getSurfaceMaterial(
								height,
								worldX,
								worldZ
							)

					else

						material =
							getDeepMaterial()

					end

				end


				--------------------------------------------------
				-- WATER
				--------------------------------------------------

				local liquidOccupancy = 0


				if
					WorldConfig.WATER_ENABLED
					and height < WorldConfig.SEA_LEVEL
				then

					local waterBottom =
						math.max(
							height,
							cellBottom
						)

					local waterTop =
						math.min(
							WorldConfig.SEA_LEVEL,
							cellTop
						)


					if waterTop > waterBottom then

						liquidOccupancy =
							clamp(
								(waterTop - waterBottom)
								/ RESOLUTION,

								0,

								1
							)

					end

				end


				--------------------------------------------------
				-- Store voxel
				--------------------------------------------------

				materials[ix][iy][iz] =
					material

				occupancy[ix][iy][iz] =
					solidOccupancy

				waterOccupancy[ix][iy][iz] =
					liquidOccupancy

			end

		end

	end


	--------------------------------------------------------------
	-- Write the entire chunk in one terrain operation.
	--
	-- WriteVoxelChannels lets us write solid terrain and water
	-- occupancy together.
	--------------------------------------------------------------

	local region =
		Region3.new(
			Vector3.new(
				chunkMinX,
				bottom,
				chunkMinZ
			),

			Vector3.new(
				chunkMaxX,
				top,
				chunkMaxZ
			)
		)


	Terrain:WriteVoxelChannels(
		region,
		RESOLUTION,

		{
			SolidMaterial = materials,
			SolidOccupancy = occupancy,
			LiquidOccupancy = waterOccupancy,
		}
	)

end


--==============================================================
-- GENERATE WORLD
--==============================================================

function TerrainGenerator.Generate()

	print("==============================================")
	print("THYVERRA TERRAIN GENERATION")
	print("==============================================")

	print("World Size:", WorldConfig.WORLD_SIZE)
	print("Voxel Resolution:", RESOLUTION)
	print("Chunk Size:", CHUNK_SIZE)
	print("Seed:", WorldConfig.SEED)


	--------------------------------------------------------------
	-- Clear existing terrain
	--------------------------------------------------------------

	Terrain:Clear()


	--------------------------------------------------------------
	-- Remove Baseplate
	--------------------------------------------------------------

	local baseplate =
		Workspace:FindFirstChild("Baseplate")

	if baseplate then
		baseplate:Destroy()
	end


	--------------------------------------------------------------
	-- Terrain boundaries
	--------------------------------------------------------------

	local halfSize =
		WorldConfig.WORLD_SIZE / 2


	--------------------------------------------------------------
	-- Generate chunks
	--------------------------------------------------------------

	local chunksPerAxis =
		WorldConfig.WORLD_SIZE
		/
		CHUNK_SIZE


	local totalChunks =
		chunksPerAxis
		*
		chunksPerAxis


	local completedChunks = 0


	for chunkX = 0, chunksPerAxis - 1 do

		for chunkZ = 0, chunksPerAxis - 1 do

			local chunkMinX =
				-halfSize
				+
				chunkX
				*
				CHUNK_SIZE


			local chunkMinZ =
				-halfSize
				+
				chunkZ
				*
				CHUNK_SIZE


			generateChunk(
				chunkMinX,
				chunkMinZ
			)


			completedChunks += 1


			local progress =
				math.floor(
					(completedChunks / totalChunks)
					* 100
				)


			print(
				"Terrain:",
				progress .. "%",
				"(" ..
					completedChunks ..
					"/" ..
					totalChunks ..
					" chunks)"
			)


			-- Give Studio/server time between chunks.
			task.wait()

		end

	end


	--==============================================================
	-- TERRAIN WATER APPEARANCE
	--==============================================================

	Terrain.WaterTransparency = 0.25
	Terrain.WaterReflectance = 0.35
	Terrain.WaterWaveSize = 0.15
	Terrain.WaterWaveSpeed = 8


	--------------------------------------------------------------
	-- Position spawn
	--------------------------------------------------------------

	local spawn =
		Workspace:FindFirstChildOfClass(
			"SpawnLocation"
		)


	if spawn then

		local spawnHeight =
			TerrainGenerator.GetHeight(0, 0)


		spawn.CFrame =
			CFrame.new(
				0,
				spawnHeight + 8,
				0
			)

	end


	print("==============================================")
	print("THYVERRA TERRAIN COMPLETE")
	print("==============================================")

end


return TerrainGenerator