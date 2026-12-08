-- Pirate Blocks: sea-fruits with powers (original content)
local S = minetest.get_translator("pb_fruits")

pb_fruits = {}

-- name, texture, satiation, effect key
local fruits = {
	{"stretchberry", "Stretchberry", "pb_stretchberry.png", 4, "rubber"},
	{"flamefruit", "Flamefruit", "pb_flamefruit.png", 3, "fire_resist"},
	{"frostfruit", "Frostfruit", "pb_frostfruit.png", 3, "freeze"},
	{"thunderfruit", "Thunderfruit", "pb_thunderfruit.png", 3, "speed"},
	{"tidefruit", "Tidefruit", "pb_tidefruit.png", 3, "water"},
	{"beastfruit", "Beastfruit", "pb_beastfruit.png", 3, "strength"},
	{"smokefruit", "Smokefruit", "pb_smokefruit.png", 3, "vanish"},
	{"magmafruit", "Magmafruit", "pb_magmafruit.png", 3, "magma"},
	{"flashfruit", "Flashfruit", "pb_flashfruit.png", 3, "blink"},
}

for _, f in ipairs(fruits) do
	local id, desc, tex, sat, effect = f[1], f[2], f[3], f[4], f[5]
	minetest.register_craftitem("pb_fruits:" .. id, {
		description = S(desc) .. "\n" .. minetest.colorize("#aaaaaa", S("A mysterious sea-fruit. Eating it may change you.")),
		inventory_image = tex,
		wield_image = tex,
		groups = {food = 2, eatable = sat, pb_fruit = 1},
		on_use = function(itemstack, user, pointed_thing)
			if not user or not user:is_player() then return end
			local name = user:get_player_name()
			if effect == "rubber" then
				user:get_meta():set_int("pb_rubber", 1)
				minetest.chat_send_player(name, minetest.colorize("#c060ff",
					S("You ate the Stretchberry! Your body is rubber! (but the sea rejects you)")))
				if pb_rubber and pb_rubber.on_gained then pb_rubber.on_gained(user) end
				if pb_story and pb_story.on_event then pb_story.on_event(user, "ate_stretchberry") end
			else
				if pb_rubber and pb_rubber.on_fruit then pb_rubber.on_fruit(user, effect) end
				minetest.chat_send_player(name, minetest.colorize("#ffd060",
					S("You ate the @1!", desc)))
			end
			return minetest.do_item_eat(sat, nil, itemstack, user, pointed_thing)
		end,
	})
end

-- Stretchberry bush: a rare plant that drops the fruit
minetest.register_node("pb_fruits:stretchberry_bush", {
	description = S("Stretchberry Bush"),
	drawtype = "plantlike",
	tiles = {"pb_bush.png"},
	inventory_image = "pb_bush.png",
	wield_image = "pb_bush.png",
	paramtype = "light",
	sunlight_propagates = true,
	walkable = false,
	selection_box = {type = "fixed", fixed = {-0.3, -0.5, -0.3, 0.3, 0.4, 0.3}},
	groups = {snappy = 3, flora = 1, attached_node = 1, pb_bush = 1},
	drop = {
		max_items = 2,
		items = {
			{items = {"pb_fruits:stretchberry"}, rarity = 1},
			{items = {"pb_fruits:stretchberry"}, rarity = 2},
		},
	},
})

-- Scatter a few bushes on jungle grass across the overworld surface
minetest.register_decoration({
	name = "pb_fruits:stretchberry_bush",
	deco_type = "simple",
	place_on = {"mcl_core:dirt_with_grass", "mcl_jungletree:junglegrass", "mcl_core:dirt"},
	sidelen = 16,
	noise_params = {
		offset = 0,
		scale = 0.002,
		spread = {x = 250, y = 250, z = 250},
		seed = 907,
		octaves = 3,
		persist = 0.66,
	},
	biomes = {"Jungle", "JungleEdge", "BambooJungle", "Jungle_shore", "JungleEdgeM", "Forest", "Plains"},
	y_min = 1,
	y_max = 80,
	decoration = "pb_fruits:stretchberry_bush",
})

-- Simple guaranteed sources too: starter chest loot via pb_story gives one.
minetest.log("action", "[pb_fruits] loaded")
