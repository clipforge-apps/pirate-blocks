-- Pirate Blocks: the First Crown storyline (original content)
local S = minetest.get_translator("pb_story")

pb_story = {}

local QUESTS = {
	S("Talk to Captain Zaid at the camp"),
	S("Chop 3 logs (punch-hold a tree trunk)"),
	S("Craft a Wood Sword at a crafting table"),
	S("Find a Stretchberry bush and eat a Stretchberry"),
	S("Rubber test: defeat 3 of Rusk's guards"),
	S("Recruit Mira and Brock (talk to them)"),
	S("Defeat Captain Rusk"),
	S("Mine 4 iron ore in the caves"),
	S("Defeat Warden Vex"),
	S("Defeat Admiral Kord"),
	S("Bring 3 diamonds to Sage Orven"),
	S("Defeat Admiral Solkar"),
	S("Claim the First Crown treasure!"),
}

local function quest(player)
	return player:get_meta():get_int("pb_quest")
end

local function tell(player, msg, color)
	minetest.chat_send_player(player:get_player_name(),
		minetest.colorize(color or "#80e0a0", msg))
end

local function show_quest(player)
	local q = quest(player)
	if q <= #QUESTS then
		tell(player, S("Quest @1/@2: @3", q, #QUESTS, QUESTS[q]), "#ffd060")
	end
end

local function advance(player)
	local q = quest(player) + 1
	player:get_meta():set_int("pb_quest", q)
	minetest.sound_play({name = "pb_quest", gain = 0.7}, {to_player = player:get_player_name()}, true)
	tell(player, S("Quest complete!"), "#ffe080")
	show_quest(player)
	if pb_story["on_quest_" .. q] then pb_story["on_quest_" .. q](player) end
end

-- ---------- entities ----------
local function npc_entity(tex, nametag)
	return {
		initial_properties = {
			physical = true,
			collide_with_objects = true,
			collisionbox = {-0.3, 0, -0.3, 0.3, 1.7, 0.3},
			visual = "upright_sprite",
			textures = {tex},
			visual_size = {x = 1.2, y = 1.2},
			nametag = nametag,
			nametag_color = "#ffe090",
			hp_max = 100,
		},
		pb_npc = true,
		on_activate = function(self, staticdata)
			self.object:set_armor_groups({immortal = 1, fleshy = 0})
		end,
		on_rightclick = function(self, clicker)
			if clicker and clicker:is_player() then
				pb_story.on_talk(clicker, nametag)
			end
		end,
	}
end

local function mob_entity(tex, nametag, hp, dmg, kind)
	return {
		initial_properties = {
			physical = true,
			collide_with_objects = true,
			collisionbox = {-0.3, 0, -0.3, 0.3, 1.7, 0.3},
			visual = "upright_sprite",
			textures = {tex},
			visual_size = {x = 1.2, y = 1.2},
			nametag = nametag,
			nametag_color = "#ff6060",
			hp_max = hp,
		},
		pb_kind = kind,
		_dmg = dmg,
		_t = 0,
		on_step = function(self, dtime)
			self._t = self._t + dtime
			if self._t < 0.4 then return end
			self._t = 0
			local pos = self.object:get_pos()
			local nearest, nd = nil, 14
			for _, p in ipairs(minetest.get_connected_players()) do
				local d = vector.distance(pos, p:get_pos())
				if d < nd then nearest = p; nd = d end
			end
			if not nearest then self.object:set_velocity({x=0,y=-9,z=0}) return end
			local tp = nearest:get_pos()
			if nd > 1.8 then
				local dir = vector.direction(pos, tp)
				local v = {x = dir.x * 3, y = -9, z = dir.z * 3}
				self.object:set_velocity(v)
				local yaw = math.atan2(dir.x, dir.z)
				self.object:set_yaw(yaw)
			else
				self.object:set_velocity({x=0,y=-9,z=0})
				if nearest:get_hp() > 0 then
					nearest:punch(self.object, 1.0, {
						full_punch_interval = 1.0,
						damage_groups = {fleshy = self._dmg},
					}, vector.direction(pos, tp))
				end
			end
		end,
		on_death = function(self, killer)
			if killer and killer:is_player() then
				pb_story.on_kill(killer, kind)
			elseif killer and killer:get_luaentity() and killer:get_luaentity()._owner then
				local o = minetest.get_player_by_name(killer:get_luaentity()._owner)
				if o then pb_story.on_kill(o, kind) end
			end
		end,
	}
end

minetest.register_entity("pb_story:zaid", npc_entity("pb_zaid.png", "Captain Zaid"))
minetest.register_entity("pb_story:mira", npc_entity("pb_mira.png", "Mira"))
minetest.register_entity("pb_story:brock", npc_entity("pb_brock.png", "Brock"))
minetest.register_entity("pb_story:orven", npc_entity("pb_orven.png", "Sage Orven"))
minetest.register_entity("pb_story:guard", mob_entity("pb_guard.png", "Rusk Guard", 10, 2, "guard"))
minetest.register_entity("pb_story:rusk", mob_entity("pb_rusk.png", "Captain Rusk", 30, 3, "rusk"))
minetest.register_entity("pb_story:vex", mob_entity("pb_vex.png", "Warden Vex", 40, 4, "vex"))
minetest.register_entity("pb_story:kord", mob_entity("pb_kord.png", "Admiral Kord", 50, 5, "kord"))
minetest.register_entity("pb_story:solkar", mob_entity("pb_solkar.png", "Admiral Solkar", 70, 6, "solkar"))

-- treasure chest
minetest.register_node("pb_story:chest", {
	description = S("First Crown Chest"),
	tiles = {"pb_chest.png"},
	drawtype = "nodebox",
	node_box = {type = "fixed", fixed = {-0.4, -0.5, -0.4, 0.4, 0.1, 0.4}},
	paramtype2 = "facedir",
	groups = {snappy = 2, choppy = 2, pb_chest = 1},
	on_rightclick = function(pos, node, clicker)
		if not clicker or not clicker:is_player() then return end
		if quest(clicker) == 12 then
			local inv = clicker:get_inventory()
			inv:add_item("main", "mcl_core:diamond 10")
			inv:add_item("main", "mcl_core:goldblock 5")
			minetest.remove_node(pos)
			tell(clicker, S("THE FIRST CROWN IS YOURS! You are the Pirate King of these seas!"), "#ffe040")
			tell(clicker, S("Story complete. The world is yours - keep sailing, keep building!"), "#ffe040")
			clicker:get_meta():set_int("pb_quest", 13)
		else
			tell(clicker, S("A sealed chest. Finish your quest first."), "#c0c0c0")
		end
	end,
})

-- ---------- camp setup ----------
local function find_ground(pos)
	for y = 0, 40 do
		local p = {x = pos.x, y = pos.y - y, z = pos.z}
		local n = minetest.get_node(p)
		if minetest.registered_nodes[n.name] and minetest.registered_nodes[n.name].walkable then
			return {x = pos.x, y = p.y + 1, z = pos.z}
		end
	end
	return pos
end

local camp_done = false
local function setup_camp(player)
	if camp_done then return end
	camp_done = true
	local spawn = player:get_pos()
	local g = find_ground({x = spawn.x + 4, y = spawn.y + 20, z = spawn.z + 4})
	pb_story.camp = g
	minetest.after(3, function()
		minetest.add_entity(vector.add(g, {x = 0, y = 0, z = 0}), "pb_story:zaid")
		minetest.add_entity(vector.add(g, {x = 2, y = 0, z = 1}), "pb_story:mira")
		minetest.add_entity(vector.add(g, {x = -2, y = 0, z = 1}), "pb_story:brock")
		minetest.add_entity(vector.add(g, {x = 4, y = 0, z = -2}), "pb_story:orven")
		minetest.set_node(vector.add(g, {x = 1, y = 0, z = -3}), {name = "pb_story:chest"})
	end)
end

minetest.register_on_newplayer(function(player)
	player:get_meta():set_int("pb_quest", 1)
	local inv = player:get_inventory()
	inv:add_item("main", "mcl_tools:axe_wood")
	inv:add_item("main", "mcl_farming:bread 5")
	minetest.after(4, function()
		tell(player, S("Welcome to PIRATE BLOCKS!"), "#ffe040")
		tell(player, S("The legend says a rubber-fruit made one sailor the Pirate King."), "#ffe040")
		show_quest(player)
	end)
	setup_camp(player)
end)

minetest.register_on_joinplayer(function(player)
	if player:get_meta():get_int("pb_quest") == 0 then
		player:get_meta():set_int("pb_quest", 1)
	end
	setup_camp(player)
end)

-- ---------- event hooks ----------
function pb_story.on_event(player, ev)
	if ev == "ate_stretchberry" and quest(player) == 4 then
		-- spawn 3 guards near camp for the rubber test
		local g = pb_story.camp or player:get_pos()
		minetest.after(2, function()
			for i = 1, 3 do
				minetest.add_entity(vector.add(g, {x = 4 + i * 2, y = 1, z = 6}), "pb_story:guard")
			end
			tell(player, S("Rusk's guards found the camp. Defend yourself! (use the Spring Pistol)"), "#ff8080")
		end)
		advance(player)
	end
end

local boss_for_quest = {[7] = "pb_story:rusk", [9] = "pb_story:vex", [10] = "pb_story:kord", [12] = "pb_story:solkar"}
local boss_names = {[7] = "Captain Rusk", [9] = "Warden Vex", [10] = "Admiral Kord", [12] = "Admiral Solkar"}

function pb_story.on_talk(player, who)
	local q = quest(player)
	if who == "Captain Zaid" then
		if q == 1 then
			tell(player, S("Zaid: So you want to be Pirate King? Start with an axe and a strong back."))
			advance(player)
		elseif q == 5 then
			-- guards defeated check happens via on_kill; if player talks early:
			tell(player, S("Zaid: Deal with those guards first!"))
		elseif q == 6 then
			tell(player, S("Zaid: Rusk awaits on the shore. I will call him out. Ready?"))
			local g = pb_story.camp or player:get_pos()
			minetest.add_entity(vector.add(g, {x = 6, y = 1, z = -6}), boss_for_quest[7])
			tell(player, S("Captain Rusk has appeared!"), "#ff8080")
			advance(player)
		elseif q == 9 then
			tell(player, S("Zaid: Vex guards the forge caves. I will draw him out."))
			local g = pb_story.camp or player:get_pos()
			minetest.add_entity(vector.add(g, {x = 6, y = 1, z = -6}), boss_for_quest[9])
			advance(player)
		elseif q == 10 then
			tell(player, S("Zaid: Admiral Kord blocks the strait. Face him!"))
			local g = pb_story.camp or player:get_pos()
			minetest.add_entity(vector.add(g, {x = 6, y = 1, z = -6}), boss_for_quest[10])
			advance(player)
		elseif q == 12 then
			tell(player, S("Zaid: SOLKAR! The tyrant himself. End this!"))
			local g = pb_story.camp or player:get_pos()
			minetest.add_entity(vector.add(g, {x = 6, y = 1, z = -6}), boss_for_quest[12])
			advance(player)
		else
			tell(player, S("Zaid: Keep at it, sailor."))
			show_quest(player)
		end
	elseif who == "Mira" then
		if q == 6 then
			player:get_meta():set_int("pb_mira", 1)
			tell(player, S("Mira: Nice moves. I'm in."))
			maybe_recruited(player)
		else
			tell(player, S("Mira: The sea-fruit legend is real. I saw a rubber man once."))
		end
	elseif who == "Brock" then
		if q == 6 then
			player:get_meta():set_int("pb_brock", 1)
			tell(player, S("Brock: You fight like a spring storm. Count me in."))
			maybe_recruited(player)
		else
			tell(player, S("Brock: Rusk took my ship. I want it back."))
		end
	elseif who == "Sage Orven" then
		if q == 11 then
			local inv = player:get_inventory()
			if inv:contains_item("main", "mcl_core:diamond 3") then
				inv:remove_item("main", "mcl_core:diamond 3")
				tell(player, S("Orven: Three Dream Diamonds... the seal breaks. Solkar will answer for his crimes."))
				advance(player)
			else
				tell(player, S("Orven: Bring me 3 diamonds, and I will unseal Solkar's hiding place."))
			end
		else
			tell(player, S("Orven: The First Crown sleeps in the chest by the camp."))
		end
	end
end

function maybe_recruited(player)
	local m = player:get_meta()
	if m:get_int("pb_mira") == 1 and m:get_int("pb_brock") == 1 and quest(player) == 6 then
		advance(player)
	end
end

local kills = {}
function pb_story.on_kill(player, kind)
	local name = player:get_player_name()
	kills[name] = kills[name] or {}
	kills[name][kind] = (kills[name][kind] or 0) + 1
	local q = quest(player)
	if kind == "guard" and q == 5 then
		local n = kills[name].guard
		tell(player, S("Guards defeated: @1/3", n))
		if n >= 3 then advance(player) end
	elseif kind == "rusk" and q == 7 then
		tell(player, S("Captain Rusk is beaten! The shore is free."), "#ffe080")
		advance(player)
	elseif kind == "vex" and q == 9 then
		advance(player)
	elseif kind == "kord" and q == 10 then
		advance(player)
	elseif kind == "solkar" and q == 12 then
		tell(player, S("SOLKAR HAS FALLEN! Claim your treasure!"), "#ffe040")
		advance(player)
	end
end

-- chopping logs (quest 2)
minetest.register_on_dignode(function(pos, oldnode, digger)
	if not digger or not digger:is_player() then return end
	local q = quest(digger)
	if q == 2 and oldnode.name:find("tree") then
		local m = digger:get_meta()
		local n = m:get_int("pb_logs") + 1
		m:set_int("pb_logs", n)
		tell(digger, S("Logs chopped: @1/3", n))
		if n >= 3 then advance(digger) end
	end
	-- iron ore (quest 8)
	if q == 8 and oldnode.name:find("iron") and oldnode.name:find("ore") then
		local m = digger:get_meta()
		local n = m:get_int("pb_iron") + 1
		m:set_int("pb_iron", n)
		tell(digger, S("Iron ore mined: @1/4", n))
		if n >= 4 then advance(digger) end
	end
end)

-- crafting wood sword (quest 3)
minetest.register_on_craft(function(itemstack, player, old_craft_grid, craft_inv)
	if quest(player) == 3 and itemstack:get_name():find("sword") then
		advance(player)
	end
end)

-- quest reminder command
minetest.register_chatcommand("quest", {
	description = S("Show your current Pirate Blocks quest"),
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if player then show_quest(player) end
		return true
	end,
})

minetest.log("action", "[pb_story] loaded")

-- ---------- rubber form unlocks along the story path ----------
-- order mirrors the legend: speed first, then giant, then bounce + hardening,
-- then the serpent style, and the sun awakening before the final battle
local function unlock_on(quest_no, forms, note)
	pb_story["on_quest_" .. quest_no] = function(player)
		if pb_rubber and pb_rubber.unlock_form then
			for _, f in ipairs(forms) do pb_rubber.unlock_form(player, f) end
		end
		if note then tell(player, note, "#c060ff") end
	end
end
unlock_on(6, {"fleet"}, "Your rubber body learned a new trick: Fleet Form!")
unlock_on(7, {"titan"}, "Iron in your blood, giants in your fists: Titan Form!")
unlock_on(9, {"balloon", "ironhide"}, "Your crew's faith makes you bounce and harden: Balloon Form and Ironhide Form!")
unlock_on(11, {"coil"}, "Kord's serpents taught you their style: Coil Form!")
unlock_on(12, {"dawn"}, "Orven awakens the sun in your rubber body: Dawn Form!")
