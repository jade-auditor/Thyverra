--==============================================================
-- QYRAETH
-- Realm I — Thyverra
-- The Verdant Heavens
--
-- RainforestGenerator
--
-- Creates the first procedural rainforest vegetation layer.
--
-- This first version is intentionally small and controlled.
-- It is a development test for:
--
-- 1. Finding Rainforest biome locations
-- 2. Reading terrain height
-- 3. Procedurally creating trees
-- 4. Placing trees deterministically
--
-- More advanced vegetation will be added later.
--==============================================================

local RainforestGenerator = {}

local Workspace = game:GetService("Workspace")

local WorldConfig = require(script.Parent.WorldConfig)
local BiomeGenerator = require(script.Parent.BiomeGenerator)
local TerrainGenerator = require(script.Parent.TerrainGenerator)
local ServerStorage = game:GetService("ServerStorage")


--==============================================================
-- DEVELOPMENT SETTINGS
--==============================================================

local TREE_COUNT = 1000

local SEARCH_RADIUS = 350

local MIN_TREE_DISTANCE = 30

local SPAWN_CLEAR_RADIUS = 60

local WATER_CLEARANCE = 3

local PALM_CHANCE = 0.6
local PALM_MIN_DISTANCE = 10
local PALM_MAX_DISTANCE = 18


local ROCK_COUNT = 500
local MIN_ROCK_DISTANCE = 8
local ROCK_MIN_SCALE = 0.7
local ROCK_MAX_SCALE = 1.3


local MONSTERA_COUNT = 600
local MIN_MONSTERA_DISTANCE = 5
local MONSTERA_MIN_SCALE = 0.7
local MONSTERA_MAX_SCALE = 1.1


local FERN_COUNT = 1000
local MIN_FERN_DISTANCE = 4
local FERN_MIN_SCALE = 0.7
local FERN_MAX_SCALE = 1.1


local BUSH_COUNT = 500
local MIN_BUSH_DISTANCE = 6
local BUSH_MIN_SCALE = 0.7
local BUSH_MAX_SCALE = 1.1



--==============================================================
-- TREE CONTAINER
--==============================================================

local function getTreeFolder()

	local folder =
		Workspace:FindFirstChild("RainforestVegetation")

	if not folder then

		folder = Instance.new("Folder")

		folder.Name = "RainforestVegetation"

		folder.Parent = Workspace

	end

	return folder

end


--==============================================================
-- TREE CREATION
--==============================================================

local function getTreeTemplates()

	local treesFolder =
		ServerStorage
		:WaitForChild("VegetationAssets")
		:WaitForChild("Trees")

	local trees = {}

	for _, object in ipairs(treesFolder:GetChildren()) do

		if object:IsA("Model") then
			table.insert(trees, object)
		end

	end

	return trees

end

local function createAssetTree(
	position,
	scale,
	parent,
	random
)

	local treeTemplates = getTreeTemplates()

	if #treeTemplates == 0 then
		warn("No tree assets found in VegetationAssets/Trees")
		return nil
	end

	local template = treeTemplates[random:NextInteger(1, #treeTemplates)]

	local tree =
		template:Clone()

	tree.Name = "RainforestTree"

	tree.Parent = parent

	tree:ScaleTo(scale)

	local rotation =
		CFrame.Angles(
			0,
			random:NextNumber(0, math.pi * 2),
			0
		)

	tree:PivotTo(
		CFrame.new(position) * rotation
	)

	local boundingBoxCFrame, boundingBoxSize =
		tree:GetBoundingBox()

	local bottomY =
		boundingBoxCFrame.Position.Y
	- (boundingBoxSize.Y / 2)

	local correction =
		position.Y - bottomY

	tree:PivotTo(
		tree:GetPivot()
			* CFrame.new(0, correction, 0)
	)

	return tree

end



--==============================================================
-- ROCK CREATION
--==============================================================

local function getRockTemplates()

	local rocksFolder =
		ServerStorage
		:WaitForChild("VegetationAssets")
		:WaitForChild("Rocks")

	local rocks = {}

	for _, object in ipairs(rocksFolder:GetChildren()) do

		if object:IsA("Model") then
			table.insert(rocks, object)
		end

	end

	return rocks

end


local function createAssetRock(
	position,
	scale,
	parent,
	random
)

	local rockTemplates = getRockTemplates()

	if #rockTemplates == 0 then
		warn("No rock assets found in VegetationAssets/Rocks")
		return nil
	end

	local template =
		rockTemplates[
		random:NextInteger(
		1,
		#rockTemplates
	)
	]

	local rock =
		template:Clone()

	rock.Name = "RainforestRock"

	rock.Parent = parent

	rock:ScaleTo(scale)

	local rotation =
		CFrame.Angles(
			0,
			random:NextNumber(
				0,
				math.pi * 2
			),
			0
		)

	rock:PivotTo(
		CFrame.new(position)
			* rotation
	)

	local boundingBoxCFrame, boundingBoxSize =
		rock:GetBoundingBox()

	local bottomY =
		boundingBoxCFrame.Position.Y
	- (boundingBoxSize.Y / 2)

	local correction =
		position.Y - bottomY

	rock:PivotTo(
		rock:GetPivot()
			* CFrame.new(
				0,
				correction - 0.5,
				0
			)
	)

	return rock

end



--==============================================================
-- MONSTERA CREATION
--==============================================================

local function getMonsteraTemplates()

	local monsterasFolder =
		ServerStorage
		:WaitForChild("VegetationAssets")
		:WaitForChild("Monsteras")

	local monsteras = {}

	for _, object in ipairs(monsterasFolder:GetChildren()) do

		if object:IsA("Model") then
			table.insert(monsteras, object)
		end

	end

	return monsteras

end


local function createAssetMonstera(
	position,
	scale,
	parent,
	random
)

	local monsteraTemplates =
		getMonsteraTemplates()

	if #monsteraTemplates == 0 then
		warn("No Monstera assets found in VegetationAssets/Monsteras")
		return nil
	end

	-- Randomly choose from every Monstera model
	local template =
		monsteraTemplates[
		random:NextInteger(
		1,
		#monsteraTemplates
	)
	]

	local monstera =
		template:Clone()

	monstera.Name = "RainforestMonstera"

	monstera.Parent = parent

	monstera:ScaleTo(scale)

	local rotation =
		CFrame.Angles(
			0,
			random:NextNumber(
				0,
				math.pi * 2
			),
			0
		)

	monstera:PivotTo(
		CFrame.new(position)
			* rotation
	)

	-- Place the bottom of the plant on the terrain
	local boundingBoxCFrame, boundingBoxSize =
		monstera:GetBoundingBox()

	local bottomY =
		boundingBoxCFrame.Position.Y
	- (boundingBoxSize.Y / 2)

	local correction =
		position.Y - bottomY

	monstera:PivotTo(
		monstera:GetPivot()
			* CFrame.new(
				0,
				correction,
				0
			)
	)

	return monstera

end


--==============================================================
-- FERN CREATION
--==============================================================

local function getFernTemplates()

	local fernsFolder =
		ServerStorage
		:WaitForChild("VegetationAssets")
		:WaitForChild("Ferns")

	local ferns = {}

	for _, object in ipairs(fernsFolder:GetChildren()) do

		if object:IsA("Model") then
			table.insert(ferns, object)
		end

	end

	return ferns

end


local function createAssetFern(
	position,
	scale,
	parent,
	random
)

	local fernTemplates =
		getFernTemplates()

	if #fernTemplates == 0 then
		warn("No Fern assets found in VegetationAssets/Ferns")
		return nil
	end

	-- Randomly choose from all Fern models
	local template =
		fernTemplates[
		random:NextInteger(
		1,
		#fernTemplates
	)
	]

	local fern =
		template:Clone()

	fern.Name = "RainforestFern"

	fern.Parent = parent

	fern:ScaleTo(scale)

	local rotation =
		CFrame.Angles(
			0,
			random:NextNumber(
				0,
				math.pi * 2
			),
			0
		)

	fern:PivotTo(
		CFrame.new(position)
			* rotation
	)

	-- Place bottom of fern on terrain
	local boundingBoxCFrame, boundingBoxSize =
		fern:GetBoundingBox()

	local bottomY =
		boundingBoxCFrame.Position.Y
	- (boundingBoxSize.Y / 2)

	local correction =
		position.Y - bottomY

	fern:PivotTo(
		fern:GetPivot()
			* CFrame.new(
				0,
				correction,
				0
			)
	)

	return fern

end




--==============================================================
-- BUSH CREATION
--==============================================================

local function getBushTemplates()

	local bushesFolder =
		ServerStorage
		:WaitForChild("VegetationAssets")
		:WaitForChild("Bushes")

	local bushes = {}

	for _, object in ipairs(bushesFolder:GetChildren()) do

		if object:IsA("Model") then
			table.insert(bushes, object)
		end

	end

	return bushes

end


local function createAssetBush(
	position,
	scale,
	parent,
	random
)

	local bushTemplates =
		getBushTemplates()

	if #bushTemplates == 0 then
		warn("No Bush assets found in VegetationAssets/Bushes")
		return nil
	end

	-- Randomly choose from all Bush models
	local template =
		bushTemplates[
		random:NextInteger(
		1,
		#bushTemplates
	)
	]

	local bush =
		template:Clone()

	bush.Name = "RainforestBush"

	for _, descendant in bush:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
		end
	end

	bush.Parent = parent



	bush:ScaleTo(scale)

	local rotation =
		CFrame.Angles(
			0,
			random:NextNumber(
				0,
				math.pi * 2
			),
			0
		)

	bush:PivotTo(
		CFrame.new(position)
			* rotation
	)

	-- Place bottom of bush on terrain
	local boundingBoxCFrame, boundingBoxSize =
		bush:GetBoundingBox()

	local bottomY =
		boundingBoxCFrame.Position.Y
	- (boundingBoxSize.Y / 2)


	print(
		"Bush:",
		bush.Name,
		"Target Y:",
		position.Y,
		"Bottom Y:",
		bottomY,
		"Difference:",
		position.Y - bottomY
	)


	local correction =
		position.Y - bottomY

	bush:PivotTo(
		bush:GetPivot()
			* CFrame.new(
				0,
				correction,
				0
			)
	)

	return bush

end






--==============================================================
-- DISTANCE CHECK
--==============================================================

local function isFarEnough(
	position,
	placedTrees
)

	for _, existingPosition in ipairs(placedTrees) do

		local distance =
			(
				position
				-
				existingPosition
			).Magnitude

		if distance < MIN_TREE_DISTANCE then

			return false

		end

	end

	return true

end


--==============================================================
-- GENERATE RAINFOREST
--==============================================================

function RainforestGenerator.Generate()

	print("==============================================")
	print("THYVERRA RAINFOREST GENERATION")
	print("==============================================")


	local treeFolder =
		getTreeFolder()


	--------------------------------------------------------------
	-- Clear previous development vegetation
	--------------------------------------------------------------

	treeFolder:ClearAllChildren()


	--------------------------------------------------------------
	-- Deterministic random generator
	--
	-- Using the world seed means the same world produces the
	-- same vegetation layout.
	--------------------------------------------------------------

	local random =
		Random.new(
			WorldConfig.SEED + 1000
		)


	local placedTrees = {}

	local attempts = 0

	local maxAttempts =
		TREE_COUNT * 20


	--------------------------------------------------------------
	-- Search for valid Rainforest locations
	--------------------------------------------------------------

	while
		#placedTrees < TREE_COUNT
		and attempts < maxAttempts
	do

		attempts += 1


		----------------------------------------------------------
		-- Random position
		----------------------------------------------------------

		local x =
			random:NextNumber(
				-SEARCH_RADIUS,
				SEARCH_RADIUS
			)

		local z =
			random:NextNumber(
				-SEARCH_RADIUS,
				SEARCH_RADIUS
			)


		----------------------------------------------------------
		-- Keep trees away from spawn
		----------------------------------------------------------

		local horizontalDistance =
			Vector2.new(
				x,
				z
			).Magnitude


		if horizontalDistance < SPAWN_CLEAR_RADIUS then

			continue

		end


		----------------------------------------------------------
		-- Find terrain height
		----------------------------------------------------------

		local height =
			TerrainGenerator.GetHeight(
				x,
				z
			)


		----------------------------------------------------------
		-- Determine biome
		----------------------------------------------------------

		local biome =
			BiomeGenerator.GetBiome(
				x,
				z,
				height
			)


		----------------------------------------------------------
		-- Only Rainforest locations can receive these trees.
		----------------------------------------------------------

		if biome ~= BiomeGenerator.Biomes.RAIN_FOREST then

			continue

		end


		----------------------------------------------------------
		-- Don't place trees underwater.
		----------------------------------------------------------

		if height <= WorldConfig.SEA_LEVEL then

			continue

		end


		----------------------------------------------------------
		-- Tree position
		----------------------------------------------------------

		local position =
			Vector3.new(
				x,
				height,
				z
			)


		----------------------------------------------------------
		-- Prevent trees from spawning too close together.
		----------------------------------------------------------

		if not isFarEnough(
			position,
			placedTrees
			) then

			continue

		end


		----------------------------------------------------------
		-- Random tree size
		----------------------------------------------------------

		local scale =
			random:NextNumber(
				0.8,
				1.35
			)


		----------------------------------------------------------
		-- Create tree
		----------------------------------------------------------

		createAssetTree(
			position,
			scale,
			treeFolder,
			random
		)


		table.insert(
			placedTrees,
			position
		)


		--==============================================================
		-- PALM
		--==============================================================

		if random:NextNumber() <= PALM_CHANCE then

			local palmAssets =
				game:GetService("ServerStorage")
				:WaitForChild("VegetationAssets")
				:WaitForChild("Palms")

			local palmChoices = {}

			for _, asset in ipairs(palmAssets:GetChildren()) do
				if asset:IsA("Model") or asset:IsA("BasePart") then
					table.insert(palmChoices, asset)
				end
			end

			if #palmChoices > 0 then

				local angle =
					random:NextNumber(0, math.pi * 2)

				local distance =
					random:NextNumber(
						PALM_MIN_DISTANCE,
						PALM_MAX_DISTANCE
					)

				local palmX =
					x + math.cos(angle) * distance

				local palmZ =
					z + math.sin(angle) * distance

				local palmHeight =
					TerrainGenerator.GetHeight(
						palmX,
						palmZ
					)

				if palmHeight > WorldConfig.SEA_LEVEL then

					local palmChoices = ServerStorage.VegetationAssets.Palms:GetChildren()

					local palm = palmChoices[
						math.random(1, #palmChoices)
					]:Clone()

					palm.Parent = treeFolder

					local palmPosition =
						Vector3.new(
							palmX,
							palmHeight,
							palmZ
						)

					if palm:IsA("Model") then
						palm:PivotTo(
							CFrame.new(palmPosition)
						)
					elseif palm:IsA("BasePart") then
						palm.CFrame =
							CFrame.new(palmPosition)
					end

					for _, object in ipairs(palm:GetDescendants()) do
						if object:IsA("BasePart") then
							object.Anchored = true
						end
					end

					print(
						"Rainforest palm:",
						"Position:",
						math.floor(palmX),
						math.floor(palmHeight),
						math.floor(palmZ)
					)

				end
			end
		end


		print(
			"Rainforest tree:",
			#placedTrees,
			"|",
			"Position:",
			math.floor(x),
			math.floor(height),
			math.floor(z)
		)

	end



	--==============================================================
	-- ROCK GENERATION
	--==============================================================

	local rockTemplates =
		getRockTemplates()

	if #rockTemplates > 0 then

		local placedRocks = {}

		local rockAttempts = 0

		local maxRockAttempts =
			ROCK_COUNT * 20


		while
			#placedRocks < ROCK_COUNT
			and rockAttempts < maxRockAttempts
		do

			rockAttempts += 1


			----------------------------------------------------------
			-- Random position
			----------------------------------------------------------

			local rockX =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)

			local rockZ =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)


			----------------------------------------------------------
			-- Keep rocks away from spawn
			----------------------------------------------------------

			local horizontalDistance =
				Vector2.new(
					rockX,
					rockZ
				).Magnitude


			if horizontalDistance < SPAWN_CLEAR_RADIUS then
				continue
			end


			----------------------------------------------------------
			-- Terrain height
			----------------------------------------------------------

			local rockHeight =
				TerrainGenerator.GetHeight(
					rockX,
					rockZ
				)


			----------------------------------------------------------
			-- Determine biome
			----------------------------------------------------------

			local biome =
				BiomeGenerator.GetBiome(
					rockX,
					rockZ,
					rockHeight
				)


			if biome ~= BiomeGenerator.Biomes.RAIN_FOREST then
				continue
			end


			----------------------------------------------------------
			-- Don't place underwater
			----------------------------------------------------------

			if rockHeight <= WorldConfig.SEA_LEVEL then
				continue
			end


			local rockPosition =
				Vector3.new(
					rockX,
					rockHeight,
					rockZ
				)


			----------------------------------------------------------
			-- Prevent rocks from clustering
			----------------------------------------------------------

			local tooClose = false

			for _, existingPosition in ipairs(placedRocks) do

				if (
					rockPosition
					-
						existingPosition
					).Magnitude < MIN_ROCK_DISTANCE then

					tooClose = true

					break

				end

			end


			if tooClose then
				continue
			end


			----------------------------------------------------------
			-- Random rock size
			----------------------------------------------------------

			local scale =
				random:NextNumber(
					ROCK_MIN_SCALE,
					ROCK_MAX_SCALE
				)


			----------------------------------------------------------
			-- Create rock
			----------------------------------------------------------

			createAssetRock(
				rockPosition,
				scale,
				treeFolder,
				random
			)


			table.insert(
				placedRocks,
				rockPosition
			)

		end


		print(
			"Rainforest rocks created:",
			#placedRocks
		)


	else

		warn(
			"No rock assets found in VegetationAssets/Rocks"
		)

	end



	--==============================================================
	-- MONSTERA GENERATION
	--==============================================================

	local monsteraTemplates =
		getMonsteraTemplates()

	if #monsteraTemplates > 0 then

		local placedMonsteras = {}

		local monsteraAttempts = 0

		local maxMonsteraAttempts =
			MONSTERA_COUNT * 20


		while
			#placedMonsteras < MONSTERA_COUNT
			and monsteraAttempts < maxMonsteraAttempts
		do

			monsteraAttempts += 1


			----------------------------------------------------------
			-- Random position
			----------------------------------------------------------

			local monsteraX =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)

			local monsteraZ =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)


			----------------------------------------------------------
			-- Keep away from spawn
			----------------------------------------------------------

			local horizontalDistance =
				Vector2.new(
					monsteraX,
					monsteraZ
				).Magnitude


			if horizontalDistance < SPAWN_CLEAR_RADIUS then
				continue
			end


			----------------------------------------------------------
			-- Terrain height
			----------------------------------------------------------

			local monsteraHeight =
				TerrainGenerator.GetHeight(
					monsteraX,
					monsteraZ
				)


			----------------------------------------------------------
			-- Biome
			----------------------------------------------------------

			local biome =
				BiomeGenerator.GetBiome(
					monsteraX,
					monsteraZ,
					monsteraHeight
				)


			if biome ~= BiomeGenerator.Biomes.RAIN_FOREST then
				continue
			end


			----------------------------------------------------------
			-- Don't place underwater
			----------------------------------------------------------

			if monsteraHeight <= WorldConfig.SEA_LEVEL then
				continue
			end


			local monsteraPosition =
				Vector3.new(
					monsteraX,
					monsteraHeight,
					monsteraZ
				)


			----------------------------------------------------------
			-- Prevent clustering
			----------------------------------------------------------

			local tooClose = false

			for _, existingPosition in ipairs(placedMonsteras) do

				if (
					monsteraPosition
					-
						existingPosition
					).Magnitude < MIN_MONSTERA_DISTANCE then

					tooClose = true

					break

				end

			end


			if tooClose then
				continue
			end


			----------------------------------------------------------
			-- Random size
			----------------------------------------------------------

			local scale =
				random:NextNumber(
					MONSTERA_MIN_SCALE,
					MONSTERA_MAX_SCALE
				)


			----------------------------------------------------------
			-- Create Monstera
			----------------------------------------------------------

			createAssetMonstera(
				monsteraPosition,
				scale,
				treeFolder,
				random
			)


			table.insert(
				placedMonsteras,
				monsteraPosition
			)

		end


		print(
			"Rainforest monsteras created:",
			#placedMonsteras
		)

	else

		warn(
			"No Monstera assets found in VegetationAssets/Monsteras"
		)

	end



	--==============================================================
	-- FERN GENERATION
	--==============================================================

	local fernTemplates =
		getFernTemplates()

	if #fernTemplates > 0 then

		local placedFerns = {}

		local fernAttempts = 0

		local maxFernAttempts =
			FERN_COUNT * 20


		while
			#placedFerns < FERN_COUNT
			and fernAttempts < maxFernAttempts
		do

			fernAttempts += 1


			----------------------------------------------------------
			-- Random position
			----------------------------------------------------------

			local fernX =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)

			local fernZ =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)


			----------------------------------------------------------
			-- Keep away from spawn
			----------------------------------------------------------

			local horizontalDistance =
				Vector2.new(
					fernX,
					fernZ
				).Magnitude

			if horizontalDistance < SPAWN_CLEAR_RADIUS then
				continue
			end


			----------------------------------------------------------
			-- Terrain height
			----------------------------------------------------------

			local fernHeight =
				TerrainGenerator.GetHeight(
					fernX,
					fernZ
				)


			----------------------------------------------------------
			-- Biome
			----------------------------------------------------------

			local biome =
				BiomeGenerator.GetBiome(
					fernX,
					fernZ,
					fernHeight
				)

			if biome ~= BiomeGenerator.Biomes.RAIN_FOREST then
				continue
			end


			----------------------------------------------------------
			-- Don't place underwater
			----------------------------------------------------------

			if fernHeight <= WorldConfig.SEA_LEVEL then
				continue
			end


			local fernPosition =
				Vector3.new(
					fernX,
					fernHeight,
					fernZ
				)


			----------------------------------------------------------
			-- Prevent clustering
			----------------------------------------------------------

			local tooClose = false

			for _, existingPosition in ipairs(placedFerns) do

				if (
					fernPosition
					-
						existingPosition
					).Magnitude < MIN_FERN_DISTANCE then

					tooClose = true

					break
				end

			end


			if tooClose then
				continue
			end


			----------------------------------------------------------
			-- Random size
			----------------------------------------------------------

			local scale =
				random:NextNumber(
					FERN_MIN_SCALE,
					FERN_MAX_SCALE
				)


			----------------------------------------------------------
			-- Create Fern
			----------------------------------------------------------

			createAssetFern(
				fernPosition,
				scale,
				treeFolder,
				random
			)


			table.insert(
				placedFerns,
				fernPosition
			)

		end


		print(
			"Rainforest ferns created:",
			#placedFerns
		)

	else

		warn(
			"No Fern assets found in VegetationAssets/Ferns"
		)

	end





	--==============================================================
	-- BUSH GENERATION
	--==============================================================

	local bushTemplates =
		getBushTemplates()

	if #bushTemplates > 0 then

		local placedBushes = {}

		local bushAttempts = 0

		local maxBushAttempts =
			BUSH_COUNT * 20


		while
			#placedBushes < BUSH_COUNT
			and bushAttempts < maxBushAttempts
		do

			bushAttempts += 1


			----------------------------------------------------------
			-- Random position
			----------------------------------------------------------

			local bushX =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)

			local bushZ =
				random:NextNumber(
					-SEARCH_RADIUS,
					SEARCH_RADIUS
				)


			----------------------------------------------------------
			-- Keep away from spawn
			----------------------------------------------------------

			local horizontalDistance =
				Vector2.new(
					bushX,
					bushZ
				).Magnitude

			if horizontalDistance < SPAWN_CLEAR_RADIUS then
				continue
			end


			----------------------------------------------------------
			-- Terrain height
			----------------------------------------------------------

			local bushHeight =
				TerrainGenerator.GetHeight(
					bushX,
					bushZ
				)


			----------------------------------------------------------
			-- Biome
			----------------------------------------------------------

			local biome =
				BiomeGenerator.GetBiome(
					bushX,
					bushZ,
					bushHeight
				)

			if biome ~= BiomeGenerator.Biomes.RAIN_FOREST then
				continue
			end


			----------------------------------------------------------
			-- Don't place underwater
			----------------------------------------------------------

			if bushHeight <= WorldConfig.SEA_LEVEL + WATER_CLEARANCE then
				continue
			end


			local bushPosition =
				Vector3.new(
					bushX,
					bushHeight,
					bushZ
				)


			----------------------------------------------------------
			-- Prevent clustering
			----------------------------------------------------------

			local tooClose = false

			for _, existingPosition in ipairs(placedBushes) do

				if (
					bushPosition
					-
						existingPosition
					).Magnitude < MIN_BUSH_DISTANCE then

					tooClose = true

					break

				end

			end


			if tooClose then
				continue
			end


			----------------------------------------------------------
			-- Random size
			----------------------------------------------------------

			local scale =
				random:NextNumber(
					BUSH_MIN_SCALE,
					BUSH_MAX_SCALE
				)


			----------------------------------------------------------
			-- Create Bush
			----------------------------------------------------------

			createAssetBush(
				bushPosition,
				scale,
				treeFolder,
				random
			)


			table.insert(
				placedBushes,
				bushPosition
			)

		end


		print(
			"Rainforest bushes created:",
			#placedBushes
		)

	else

		warn(
			"No Bush assets found in VegetationAssets/Bushes"
		)

	end










	print(
		"Rainforest trees created:",
		#placedTrees
	)


	print("==============================================")
	print("THYVERRA RAINFOREST GENERATION COMPLETE")
	print("==============================================")

end


return RainforestGenerator