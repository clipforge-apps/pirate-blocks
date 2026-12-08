-- Pirate Blocks: help + intro (original content)
local S = minetest.get_translator("pb_help")

minetest.register_chatcommand("pirate", {
	description = S("Pirate Blocks help"),
	func = function(name)
		local lines = {
			"#ffe040 PIRATE BLOCKS - how to play",
			"Goal: follow the quests (/quest) and claim the First Crown.",
			"Mine blocks, craft tools, fight pirates, eat sea-fruits for powers.",
			"The Stretchberry makes your body rubber: /quest will guide you.",
			"Watch out: rubber bodies sink and weaken in the sea!",
			"",
			"#c060ff RUBBER FORMS (switch with the Rubber Form item):",
			"Deckhand Form - balanced rubber body. Moves: Spring Pistol, Rapid Barrage,",
			"Twin Palm Blast, Rocket Slingshot, Battle-Axe Drop, Rubber Snap (E).",
			"Balloon Form - huge bouncy jumps, slow falls. Skill: Cannonball (E).",
			"Fleet Form - blistering speed. Skill: Vanish Dash (E). Weapon: Jet Fists.",
			"Ironhide Form - hardened armor skin. Skill: Shock Stomp (E). Weapon: Iron Fists.",
			"Titan Form - giant fists, slow but colossal. Skill: Ground Breaker (E). Weapon: Titan Fist.",
			"Coil Form - fast serpent style, long reach. Skill: Viper Dash (E). Weapon: Coil Lash.",
			"Dawn Form - sun-awakened peak form. Skill: Rising Sun Burst (E). Weapon: Dawn Fists.",
			"New forms unlock as you finish story quests.",
			"",
			"#ffd060 Commands: /quest (current quest), /pirate (this help)",
			"/formlineup - pose statues of every rubber form",
			"/cheat - the Pirate King's cheat menu (locked; only he knows the code)",
		}
		for _, l in ipairs(lines) do minetest.chat_send_player(name, l) end
		return true
	end,
})

minetest.log("action", "[pb_help] loaded")
