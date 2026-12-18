---@type string, addonMods
local _, addonMods = ...
if not RCLootCouncil then return end

addonMods.lootLists = addonMods.lootLists or {}

-- Demon Hunter
addonMods.lootLists['DEMONHUNTER'] = {
  bis            = {
    -- Season 2
    ['Gaze of the Coiled Watcher']	= {['id'] = {271537}, ['track'] = '344', 	 	['equipped'] = false, ['slot'] = 'Head',  	  ['note'] = '', ['isSet'] = false},
    ['Aqirbane Reliquary']					= {['id'] = {268265}, ['track'] = '344', 	 	['equipped'] = false, ['slot'] = 'Neck',  	  ['note'] = '', ['isSet'] = false},
    ['Frothing Venom Spaulders']		= {['id'] = {271535}, ['track'] = '344', 	 	['equipped'] = false, ['slot'] = 'Shoulders', ['note'] = '', ['isSet'] = false},
    ['Silken Voodoo Drape']					= {['id'] = {268253}, ['track'] = '344', 	 	['equipped'] = false, ['slot'] = 'Back',  	  ['note'] = '', ['isSet'] = false},
    ['Venomcured Idol']							= {['id'] = {271538}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Hands', 	  ['note'] = '', ['isSet'] = false},
    ['Sash of the Forlorn Vessel']	= {['id'] = {268256}, ['track'] = '344', 		['equipped'] = false, ['slot'] = 'Belt',  	  ['note'] = '', ['isSet'] = false},
    ['Coiled Hex Legguards']				= {['id'] = {271536}, ['track'] = '344', 		['equipped'] = false, ['slot'] = 'Legs',  	  ['note'] = '', ['isSet'] = false},
    ['Jan\'thrazet, the Soul Fang'] = {['id'] = {271092}, ['track'] = '344', 		['equipped'] = false, ['slot'] = 'MH',  	    ['note'] = '', ['isSet'] = false},
    ['Baleful Hexblade'] 						= {['id'] = {268211}, ['track'] = '344', 		['equipped'] = false, ['slot'] = 'OH',  	    ['note'] = '', ['isSet'] = false},

    -- Season 3
    ['Functional Overload Loop']		= {['id'] = {282502}, ['track'] = '389', ['equipped'] = false, ['slot'] = 'Neck',		 ['note'] = '', ['isSet'] = false},
    ['Memory-Devouring Lamellar']		= {['id'] = {282453}, ['track'] = '389', ['equipped'] = false, ['slot'] = 'Chest',	 ['note'] = '', ['isSet'] = false},
    ['Umbra, the Devouring Maw']		= {['id'] = {282524}, ['track'] = '389', ['equipped'] = false, ['slot'] = 'OH',	     ['note'] = '', ['isSet'] = false},
    ['Band of Scheming Whispers']		= {['id'] = {282497}, ['track'] = '389', ['equipped'] = false, ['slot'] = 'Ring',    ['note'] = '', ['isSet'] = false},
    ['Harbinger\'s Eclipsing Onyx']	= {['id'] = {282514}, ['track'] = '389', ['equipped'] = false, ['slot'] = 'Trinket', ['note'] = '', ['isSet'] = false},

    -- Fabled Gear
    ['Fabled Titan Framework']			= {['id'] = {288780, 288775, 288776, 285241}, ['track'] = '389', ['equipped'] = false, ['slot'] = {'Back', 'Waist', 'Legs', 'Ring'}, ['note'] = '', ['isSet'] = false},
    ['Resplendent Fabled Ember']		= {['id'] = {288780, 288775, 288776, 285241}, ['track'] = '389', ['equipped'] = false, ['slot'] = {'Back', 'Waist', 'Legs', 'Ring'}, ['note'] = '', ['isSet'] = false},

    -- TO DO: Check later for whether these are bis or upgrades
    --['Veil of the Crystal Behemoth']    = {['id'] = {282449}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Head',     ['note'] = '', ['isSet'] = false},
    --['Mantle of Fading Stars']          = {['id'] = {282455}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Shoulder', ['note'] = '', ['isSet'] = false},
    --['Harmonious Geodebands']           = {['id'] = {282454}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Wrist',    ['note'] = '', ['isSet'] = false},
    --['Fur-Lined Crystal Grips']         = {['id'] = {282452}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Hands',    ['note'] = '', ['isSet'] = false},
    --['Abyssal Phantom Treads']          = {['id'] = {282456}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Feet',     ['note'] = '', ['isSet'] = false},
    --['Burrowerhide Stompers']           = {['id'] = {282463}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Feet',     ['note'] = '', ['isSet'] = false},
    --['Aberrant Titan Curio']            = {['id'] = {281836, 281837, 281839, 281838, 281841}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = {'Shoulder', 'Legs', 'Hands', 'Head', 'Chest'}, ['note'] = '', ['isSet'] = true, priority = 1},
    --['Ordercured Blueprint']            = {['id'] = {281836}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Shoulder', ['note'] = '', ['isSet'] = true, priority = 1},
    --['Ordercured Framework']            = {['id'] = {281839}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Hands',		 ['note'] = '', ['isSet'] = true, priority = 1},
    --['Ordercured Matrix']               = {['id'] = {281838}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Head',		 ['note'] = '', ['isSet'] = true, priority = 1},
  },
  upgrade        = {
    -- Season 3
    ['Veil of the Crystal Behemoth']    = {['id'] = {282449}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Head',     ['note'] = '', ['isSet'] = false, priority = 1},
    ['Functional Overload Loop']        = {['id'] = {282502}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Neck',     ['note'] = '', ['isSet'] = false, priority = 1},
    ['Orderforged Cannon Chain']        = {['id'] = {282501}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Neck',     ['note'] = '', ['isSet'] = false, priority = 2},
    ['Singing Crystal Torque']          = {['id'] = {282500}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Neck',     ['note'] = '', ['isSet'] = false, priority = 3},
    ['Mantle of Fading Stars']          = {['id'] = {282455}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Shoulder', ['note'] = '', ['isSet'] = false, priority = 1},
    ['Forgewatcher\'s Grand Shawl']     = {['id'] = {282504}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Back',     ['note'] = '', ['isSet'] = false, priority = 2},
    ['Shattered Graft of the Host']     = {['id'] = {290267}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Back',     ['note'] = '', ['isSet'] = false, priority = 1},
    ['Swarmslayer\'s Greatcloak']       = {['id'] = {282503}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Back',     ['note'] = '', ['isSet'] = false, priority = 3},
    ['Memory-Devouring Lamellar']       = {['id'] = {282453}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Chest',    ['note'] = '', ['isSet'] = false, priority = 1},
    ['Harmonious Geodebands']           = {['id'] = {282454}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Wrist',    ['note'] = '', ['isSet'] = false, priority = 1},
    ['Fang of Lingering Horrors']       = {['id'] = {282527}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'OH',       ['note'] = '', ['isSet'] = false, priority = 2},
    ['Schism, the Disquieting Whisper'] = {['id'] = {282544}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'OH',       ['note'] = '', ['isSet'] = false, priority = 3},
    ['Umbra, the Devouring Maw']        = {['id'] = {282524}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'OH',       ['note'] = '', ['isSet'] = false, priority = 1},
    ['Fur-Lined Crystal Grips']         = {['id'] = {282452}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Hands',    ['note'] = '', ['isSet'] = false, priority = 1},
    ['Directive Denier\'s Clasp']       = {['id'] = {282459}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Waist',    ['note'] = '', ['isSet'] = false, priority = 2},
    ['Zealous Adherent\'s Waistguard']  = {['id'] = {282451}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Waist',    ['note'] = '', ['isSet'] = false, priority = 1},
    ['Crystalline Shale Leggings']      = {['id'] = {282450}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Legs',     ['note'] = '', ['isSet'] = false, priority = 2},
    ['Matrix Disarmer\'s Leggings']     = {['id'] = {282458}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Legs',     ['note'] = '', ['isSet'] = false, priority = 1},
    ['Abyssal Phantom Treads']          = {['id'] = {282456}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Feet',     ['note'] = '', ['isSet'] = false, priority = 2},
    ['Burrowerhide Stompers']           = {['id'] = {282463}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Feet',     ['note'] = '', ['isSet'] = false, priority = 1},
    ['Band of Scheming Whispers']       = {['id'] = {282497}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Ring',     ['note'] = '', ['isSet'] = false, priority = 1},
    ['Loop of Ensnaring Shadows']       = {['id'] = {282499}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Ring',     ['note'] = '', ['isSet'] = false, priority = 2},
    ['Singularity Shredder\'s Signet']  = {['id'] = {282498}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Ring',     ['note'] = '', ['isSet'] = false, priority = 3},
    ['Enigmatic Constellation Carver']  = {['id'] = {282512}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Trinket',  ['note'] = '', ['isSet'] = false, priority = 3},
    ['Harbinger\'s Eclipsing Onyx']     = {['id'] = {282514}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Trinket',  ['note'] = '', ['isSet'] = false, priority = 1},
    --['Prism of the Endless Cosmos']     = {['id'] = {282506}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Trinket',  ['note'] = '', ['isSet'] = false, priority = 5},
    --['Prototype Pocket Forge']          = {['id'] = {282511}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Trinket',  ['note'] = '', ['isSet'] = false, priority = 6},
    ['Sliver of Resonating Echoes']     = {['id'] = {282513}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Trinket',  ['note'] = '', ['isSet'] = false, priority = 2},
    ['Worldsong Emitter']               = {['id'] = {282505}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Trinket',  ['note'] = '', ['isSet'] = false, priority = 4},

    -- Tier
    ['Aberrant Titan Curio']            = {['id'] = {281836, 281837, 281839, 281838, 281841}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = {'Shoulder', 'Legs', 'Hands', 'Head', 'Chest'}, ['note'] = '', ['isSet'] = true, priority = 1},
    ['Ordercured Blueprint']            = {['id'] = {281836}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Shoulder', ['note'] = '', ['isSet'] = true, priority = 1},
    ['Ordercured Configuration']        = {['id'] = {281837}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Legs',   	 ['note'] = '', ['isSet'] = true, priority = 1},
    ['Ordercured Framework']            = {['id'] = {281839}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Hands',		 ['note'] = '', ['isSet'] = true, priority = 1},
    ['Ordercured Matrix']               = {['id'] = {281838}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Head',		 ['note'] = '', ['isSet'] = true, priority = 1},
    ['Ordercured Schematic']            = {['id'] = {281841}, ['track'] = 'Champion', ['equipped'] = false, ['slot'] = 'Chest',		 ['note'] = '', ['isSet'] = true, priority = 1},
  },
  offspecBIS     = {
    -- Season 2
    ['Aman\'muso, Warlord\'s Vengeance'] = {['id'] = {268209}, ['track'] = '344', ['equipped'] = false, ['slot'] = 'MH', 			['note'] = 'BIS Havoc', ['isSet'] = false},
    ['Zul\'jin\'s Guillotine Technique'] = {['id'] = {270173}, ['track'] = '344', ['equipped'] = false, ['slot'] = 'Trinket', ['note'] = 'BIS Havoc', ['isSet'] = false},
    ['Voracious Heart of Ula\'tek']			 = {['id'] = {270175}, ['track'] = '344', ['equipped'] = false, ['slot'] = 'Trinket', ['note'] = 'BIS Havoc', ['isSet'] = false},
  },
	offspecUpgrade = {},
	transmog       = {},
	ignore         = {},
}

-- Warlock
addonMods.lootLists['WARLOCK'] = {
	bis            = {},
	upgrade        = {},
	offspecBIS     = {},
	offspecUpgrade = {},
	transmog       = {},
	ignore         = {},
}

-- Priest
addonMods.lootLists['PRIEST'] = {
	bis            = {
    -- Season 2
    ['Venomkeeper\'s Horrific Cowl'] = {['id'] = {271874}, ['track'] = '344', 	 ['equipped'] = false, ['slot'] = 'Head',  	 ['note'] = '', ['isSet'] = false},
    ['Silken Voodoo Drape'] 				 = {['id'] = {268253}, ['track'] = '344', 	 ['equipped'] = false, ['slot'] = 'Back',  	 ['note'] = '', ['isSet'] = false},
    ['Venomwoven Icon'] 						 = {['id'] = {270926}, ['track'] = 'Mythic', ['equipped'] = false, ['slot'] = 'Chest', 	 ['note'] = '', ['isSet'] = false},
    ['Grasps of the Eternal Shadow'] = {['id'] = {268243}, ['track'] = '344', 	 ['equipped'] = false, ['slot'] = 'Hands', 	 ['note'] = '', ['isSet'] = false},
    ['Hex Lord\'s Dooming Idol'] 	   = {['id'] = {270169}, ['track'] = '344', 	 ['equipped'] = false, ['slot'] = 'Trinket', ['note'] = 'bis ulatek', ['isSet'] = false},
    ['Jan\'thrazet, the Soul Fang']  = {['id'] = {271092}, ['track'] = '344', 	 ['equipped'] = false, ['slot'] = 'MH',  	   ['note'] = '', ['isSet'] = false},
    ['Spine of the Hissing Abyss']   = {['id'] = {268197}, ['track'] = '344', 	 ['equipped'] = false, ['slot'] = 'OH',  	   ['note'] = '', ['isSet'] = false},
  },
	upgrade        = {},
	offspecBIS     = {},
	offspecUpgrade = {},
	transmog       = {},
	ignore         = {},
}

-- Death Knight
addonMods.lootLists['DEATHKNIGHT'] = {
	bis            = {},
	upgrade        = {},
	offspecBIS     = {},
	offspecUpgrade = {},
	transmog       = {},
	ignore         = {},
}

-- Druid
addonMods.lootLists['DRUID'] = {
	bis            = {},
	upgrade        = {},
	offspecBIS     = {},
	offspecUpgrade = {},
	transmog       = {},
	ignore         = {},
}