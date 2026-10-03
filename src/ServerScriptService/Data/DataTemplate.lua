local DataTemplate = {

	-- Used for future data migrations
	DataVersion = 1,


	-- =========================
	-- CURRENCY
	-- =========================

	Currency = {
		Coins = 0
	},


	-- =========================
	-- PLAYER STATS
	-- =========================

	Stats = {
		Level = 1,
		Experience = 0,

		MaxHealth = 100,
		MaxStamina = 100,
		MaxMana = 100
	},


	-- =========================
	-- INVENTORY
	-- =========================

	Inventory = {

		-- General materials
		Materials = {
			RawMeat = 0,
			PigHide = 0
		},

		-- Consumable items
		Consumables = {
		},

		-- Quest-related items
		QuestItems = {
		}
	},


	-- =========================
	-- EQUIPMENT
	-- =========================

	Equipment = {
		Weapon = "",
		Armor = "",
		Accessory1 = "",
		Accessory2 = ""
	},


	-- =========================
	-- PROGRESSION
	-- =========================

	Progression = {

		-- Completed / active quests
		Quests = {
		},

		-- Skills and abilities
		Skills = {
		},

		-- Areas the player has discovered
		DiscoveredAreas = {
		}
	},


	-- =========================
	-- CREATURE / COLLECTION
	-- =========================

	Collection = {

		-- Creatures encountered
		DiscoveredCreatures = {
		},

		-- Creatures captured/owned, if Thyverra eventually has this system
		OwnedCreatures = {
		}
	},


	-- =========================
	-- WORLD PROGRESS
	-- =========================

	WorldProgress = {

		-- Important world events
		Events = {
		},

		-- Important NPC interactions
		NPCs = {
		},

		-- Chests / unique objects already claimed
		ClaimedObjects = {
		}
	},


	-- =========================
	-- PLAYER SETTINGS
	-- =========================

	Settings = {
		MusicVolume = 1,
		SFXVolume = 1
	}

}

return DataTemplate