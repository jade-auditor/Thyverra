--==============================================================
-- THYVERRA
-- Biome System Test
--==============================================================

local BiomeGenerator = require(script.Parent.BiomeGenerator)

print("==============================================")
print("THYVERRA BIOME SYSTEM TEST")
print("==============================================")


local testLocations = {
	{
		Name = "Central Plains",
		X = 0,
		Z = 0,
		Height = 25,
	},

	{
		Name = "Lowland",
		X = 500,
		Z = 300,
		Height = 18,
	},

	{
		Name = "Highland",
		X = -500,
		Z = 400,
		Height = 50,
	},

	{
		Name = "Mountain",
		X = 700,
		Z = -600,
		Height = 100,
	},
}


for _, location in ipairs(testLocations) do

	local biome =
		BiomeGenerator.GetBiome(
			location.X,
			location.Z,
			location.Height
		)

	print(
		location.Name,
		"|",
		"Position:",
		location.X,
		location.Z,
		"|",
		"Height:",
		location.Height,
		"|",
		"Biome:",
		biome.Name
	)

end


print("==============================================")
print("BIOME SYSTEM TEST COMPLETE")
print("==============================================")