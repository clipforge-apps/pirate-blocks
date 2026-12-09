-- Pirate Blocks: rubber body powers (original content)
local S = minetest.get_translator("pb_rubber")

pb_rubber = {}

-- ---------- the six rubber forms ----------
-- Mechanics inspired by classic stretch-hero manga transformations;
-- every name, visual and text below is original to Pirate Blocks.
local FORMS = {
	normal = {
		title = "Deckhand Form",
		desc = "Your natural rubber body. Balanced and tough.",
		speed = 1, jump = 1, gravity = 1, armor = 60,
		skin = "pb_skin_deckhand.png", tag = "#e8e8e8", size = 1.0, glow = 0,
		aura = {tex = "pb_aura_white.png", amount = 3, size = 2.0, glow = 5, vy = 0.5, spread = 0.6},
		skill = "Rubber Snap", skill_desc = "snap forward in a blink (press E)",
		skill_cd = 4,
	},
	balloon = {
		title = "Balloon Form",
		desc = "Inflated like a balloon: huge bouncy jumps, slow gentle falls.",
		speed = 0.9, jump = 1.6, gravity = 0.35, armor = 60,
		size = 1.35, sizex = 1.45, sizey = 1.3, glow = 3,
		skin = "pb_skin_balloon.png", tag = "#9fdcff",
		aura = {tex = "pb_aura_bubble.png", amount = 5, size = 3.4, glow = 8, vy = 0.7, spread = 1.0},
		skill = "Cannonball", skill_desc = "launch yourself sky-high (press E)",
		skill_cd = 8,
	},
	fleet = {
		title = "Fleet Form",
		desc = "Blood pumping hot: blistering speed and a vanishing dash.",
		speed = 1.65, jump = 1.15, gravity = 1, armor = 80, size = 0.95, glow = 8,
		skin = "pb_skin_fleet.png", tag = "#ff5a4a",
		aura = {tex = "pb_aura_red.png", amount = 7, size = 3.0, glow = 13, vy = 1.8, spread = 0.7},
		weapon = "pb_rubber:jet_fists",
		skill = "Vanish Dash", skill_desc = "dash so fast you blur (press E)",
		skill_cd = 3,
	},
	ironhide = {
		title = "Ironhide Form",
		desc = "Rubber hardened like armor plate: crushing fists, heavy guard.",
		speed = 0.85, jump = 0.95, gravity = 1, armor = 25,
		size = 1.18, sizex = 1.28, sizey = 1.15, glow = 5, arm = "ironhide",
		skin = "pb_skin_ironhide.png", tag = "#b8c2d4",
		aura = {tex = "pb_aura_iron.png", amount = 6, size = 2.6, glow = 10, vy = 0.8, spread = 1.1},
		weapon = "pb_rubber:iron_fists",
		skill = "Shock Stomp", skill_desc = "slam the ground, hurting all nearby foes (press E)",
		skill_cd = 10,
	},
	titan = {
		title = "Titan Form",
		desc = "Giant-sized fists: slow, but every blow lands like a cannon.",
		speed = 0.75, jump = 0.9, gravity = 1, armor = 50,
		size = 1.75, sizex = 1.6, sizey = 1.75, glow = 5, arm = "titan",
		skin = "pb_skin_titan.png", tag = "#ffa040",
		aura = {tex = "pb_aura_ember.png", amount = 9, size = 3.4, glow = 13, vy = 1.2, spread = 1.3},
		weapon = "pb_rubber:titan_fist",
		skill = "Ground Breaker", skill_desc = "a colossal slam that wrecks everything around you (press E)",
		skill_cd = 15,
	},
	coil = {
		title = "Coil Form",
		desc = "Serpent style: whip-fast, long-reach strikes and a viper dash.",
		speed = 1.35, jump = 1.2, gravity = 0.9, armor = 70,
		size = 1.1, sizex = 0.95, sizey = 1.12, glow = 7,
		skin = "pb_skin_coil.png", tag = "#78f090",
		aura = {tex = "pb_aura_violet.png", amount = 6, size = 2.8, glow = 12, vy = 1.0, spread = 0.9},
		weapon = "pb_rubber:coil_lash",
		skill = "Viper Dash", skill_desc = "a long coiling lunge (press E)",
		skill_cd = 4,
	},
	dawn = {
		title = "Dawn Form",
		desc = "Sun-awakened rubber: glowing, swift and mighty. The Pirate King's peak.",
		speed = 1.45, jump = 1.45, gravity = 0.9, armor = 30,
		size = 1.45, sizex = 1.35, sizey = 1.45, glow = 15,
		skin = "pb_skin_dawn.png", tag = "#ffe27a",
		aura = {tex = "pb_aura_dawn.png", amount = 12, size = 3.8, glow = 15, vy = 1.5, spread = 1.2},
		weapon = "pb_rubber:dawn_fists",
		skill = "Rising Sun Burst", skill_desc = "erupt upward in a burst of dawn fire (press E)",
		skill_cd = 18,
	},
}
local FORM_ORDER = {"normal", "balloon", "fleet", "ironhide", "titan", "coil", "dawn"}

function pb_rubber.form_def(k)
	return FORMS[k]
end

-- ---------- helpers ----------
local function add_vel(player, v)
	if player.add_velocity then player:add_velocity(v)
	else player:add_player_velocity(v) end
end

local function burst(pos, n, tex)
	minetest.add_particlespawner({
		amount = n or 30, time = 0.4,
		minpos = {x = pos.x - 1, y = pos.y + 0.2, z = pos.z - 1},
		maxpos = {x = pos.x + 1, y = pos.y + 2, z = pos.z + 1},
		minvel = {x = -2.5, y = 1, z = -2.5}, maxvel = {x = 2.5, y = 4.5, z = 2.5},
		minacc = {x = 0, y = -4, z = 0}, maxacc = {x = 0, y = -4, z = 0},
		minsize = 1, maxsize = 2.5,
		collisiondetection = false,
		texture = tex or "pb_rubber_glow.png",
		glow = 10,
	})
end

local function aoe(player, radius, dmg)
	local pos = player:get_pos()
	for _, obj in ipairs(minetest.get_objects_inside_radius(pos, radius)) do
		if obj ~= player then
			local ent = obj:get_luaentity()
			if ent and ent.name and ent.name ~= "__builtin:item" then
				obj:punch(player, 1.0, {
					full_punch_interval = 1.0,
					damage_groups = {fleshy = dmg},
				})
			end
		end
	end
end

-- ---------- form state ----------
local function unlocked_set(player)
	local raw = player:get_meta():get_string("pb_forms")
	if raw == "" then raw = "normal" end
	local set = {}
	for k in raw:gmatch("[^,]+") do set[k] = true end
	set.normal = true
	return set
end

function pb_rubber.unlock_form(player, key, silent)
	if not FORMS[key] then return end
	local meta = player:get_meta()
	local set = unlocked_set(player)
	if set[key] then return end
	local raw = meta:get_string("pb_forms")
	meta:set_string("pb_forms", (raw == "" and "normal" or raw) .. "," .. key)
	if not silent then
		minetest.chat_send_player(player:get_player_name(), minetest.colorize("#ffe040",
			S("New rubber form unlocked: @1! (use the Rubber Form item)", FORMS[key].title)))
		burst(player:get_pos(), 40)
		minetest.sound_play({name = "pb_boing", gain = 0.7}, {pos = player:get_pos()}, true)
	end
end

function pb_rubber.unlock_all(player, silent)
	for _, k in ipairs(FORM_ORDER) do pb_rubber.unlock_form(player, k, silent) end
end

local function current_form(player)
	local f = player:get_meta():get_string("pb_form")
	if f == "" or not FORMS[f] then f = "normal" end
	if not unlocked_set(player)[f] then f = "normal" end
	return f
end

-- ---------- form auras (particles) ----------
local function spawn_aura_at(pos, a, scale)
	if not a or not pos then return end
	scale = scale or 1
	local sp = (a.spread or 0.7) * scale
	local sz = a.size or 2
	minetest.add_particlespawner({
		amount = a.amount or 4,
		time = 0.9,
		minpos = {x = pos.x - sp, y = pos.y + 0.15, z = pos.z - sp},
		maxpos = {x = pos.x + sp, y = pos.y + 1.75 * scale, z = pos.z + sp},
		minvel = {x = -0.25, y = a.vy or 0.6, z = -0.25},
		maxvel = {x = 0.25, y = (a.vy or 0.6) + 0.7, z = 0.25},
		minacc = {x = 0, y = 0.15, z = 0},
		maxacc = {x = 0, y = 0.45, z = 0},
		minexptime = 0.5,
		maxexptime = 1.2,
		minsize = sz * 0.5,
		maxsize = sz,
		collisiondetection = false,
		texture = a.tex or "pb_aura_white.png",
		glow = a.glow or 8,
	})
end

local aura_timer = {}
minetest.register_globalstep(function(dtime)
	for _, player in ipairs(minetest.get_connected_players()) do
		local name = player:get_player_name()
		local m = player:get_meta()
		if m:get_int("pb_rubber") == 1 then
			aura_timer[name] = (aura_timer[name] or 0) + dtime
			if aura_timer[name] > 0.3 then
				aura_timer[name] = 0
				local f = FORMS[current_form(player)]
				if f and f.aura then
					spawn_aura_at(player:get_pos(), f.aura, f.size or 1)
				end
			end
		end
	end
end)

-- ---------- per-form 3D props (giant fist, armoured arms) ----------
-- The player keeps the standard animated b3d model; these blocky props ride
-- along with it (and with the photo statues) to give each form its silhouette.
local PROPS = {
	titan = {
		{tex = "titan", side = 1, up = 0.78, fwd = 0.34, size = {x = 0.62, y = 0.95, z = 0.62}},
	},
	ironhide = {
		{tex = "iron", side = 1, up = 0.92, fwd = 0.16, size = {x = 0.44, y = 0.96, z = 0.44}},
		{tex = "iron", side = -1, up = 0.92, fwd = 0.16, size = {x = 0.44, y = 0.96, z = 0.44}},
		-- white cloud collar: puffs sitting on the outer shoulders
		{tex = "cloud", side = 1.00, fwd = 0.26, up = 1.16, size = {x = 0.44, y = 0.34, z = 0.44}},
		{tex = "cloud", side = -1.00, fwd = 0.26, up = 1.16, size = {x = 0.44, y = 0.34, z = 0.44}},
		{tex = "cloud", side = 1.16, fwd = 0.00, up = 1.20, size = {x = 0.40, y = 0.32, z = 0.40}},
		{tex = "cloud", side = -1.16, fwd = 0.00, up = 1.20, size = {x = 0.40, y = 0.32, z = 0.40}},
		{tex = "cloud", side = 0.92, fwd = -0.24, up = 1.22, size = {x = 0.38, y = 0.30, z = 0.38}},
		{tex = "cloud", side = -0.92, fwd = -0.24, up = 1.22, size = {x = 0.38, y = 0.30, z = 0.38}},
	},
}

local PROP_TEX = {
	titan = {"pb_fist_titan_top.png", "pb_fist_titan.png", "pb_fist_titan.png",
		"pb_fist_titan.png", "pb_fist_titan.png", "pb_fist_titan.png"},
	iron = "pb_fist_iron.png",
	cloud = "pb_cloud.png",
}

-- Calibrated against the engine: the player model faces (-sin yaw, cos yaw),
-- so right is (cos yaw, sin yaw).
local function prop_world_pos(pos, yaw, size, prop)
	local fx, fz = -math.sin(yaw), math.cos(yaw)
	local rx, rz = fz, -fx
	local side = (0.30 + prop.size.x * 0.5) * size
	local fwd = prop.fwd * size
	return {
		x = pos.x + fx * fwd + rx * prop.side * side,
		y = pos.y + prop.up * size,
		z = pos.z + fz * fwd + rz * prop.side * side,
	}
end
pb_rubber.prop_world_pos = prop_world_pos

minetest.register_entity("pb_rubber:arm_aug", {
	initial_properties = {
		visual = "cube",
		textures = {"pb_fist_titan.png", "pb_fist_titan.png", "pb_fist_titan.png",
			"pb_fist_titan.png", "pb_fist_titan.png", "pb_fist_titan.png"},
		visual_size = {x = 0.62, y = 1.05, z = 0.62},
		physical = false,
		pointable = false,
		collide_with_objects = false,
		glow = 4,
	},
	on_activate = function(self, staticdata)
		local tex = PROP_TEX[staticdata or ""] or PROP_TEX.titan
		if type(tex) == "table" then
			self.object:set_properties({textures = tex})
		else
			self.object:set_properties({textures = {tex, tex, tex, tex, tex, tex}})
		end
	end,
})

-- spawn the prop set for one form at a position/yaw (used by statues)
function pb_rubber.spawn_props(pos, yaw, key, size)
	local list = PROPS[key]
	if not list then return {} end
	size = size or 1
	local out = {}
	for _, prop in ipairs(list) do
		local obj = minetest.add_entity(prop_world_pos(pos, yaw, size, prop), "pb_rubber:arm_aug", prop.tex)
		if obj then
			obj:set_properties({visual_size = {
				x = prop.size.x * size, y = prop.size.y * size, z = prop.size.z * size}})
			obj:set_yaw(yaw)
			table.insert(out, obj)
		end
	end
	return out
end

-- props that follow a player
local player_props = {}
local function set_props(player, key)
	local name = player:get_player_name()
	local cur = player_props[name]
	if cur then
		for _, obj in ipairs(cur) do pcall(function() obj:remove() end) end
		player_props[name] = nil
	end
	local list = PROPS[key]
	if not list then return end
	local f = FORMS[current_form(player)]
	local size = (f and f.size) or 1
	local yaw = player:get_look_horizontal()
	local pos = player:get_pos()
	local objs = {}
	for _, prop in ipairs(list) do
		local obj = minetest.add_entity(pos, "pb_rubber:arm_aug", prop.tex)
		if obj then
			obj:set_properties({visual_size = {
				x = prop.size.x * size, y = prop.size.y * size, z = prop.size.z * size}})
			table.insert(objs, {obj = obj, prop = prop})
		end
	end
	player_props[name] = objs
end

minetest.register_globalstep(function(dtime)
	for name, objs in pairs(player_props) do
		local player = minetest.get_player_by_name(name)
		local pos, yaw
		if player then
			local ok
			ok, pos = pcall(function() return player:get_pos() end)
			if not ok then pos = nil end
		end
		if player and pos then
			yaw = player:get_look_horizontal()
			local f = FORMS[current_form(player)]
			local size = (f and f.size) or 1
			for _, entry in ipairs(objs) do
				entry.obj:set_pos(prop_world_pos(pos, yaw, size, entry.prop))
				entry.obj:set_yaw(yaw)
			end
		else
			for _, entry in ipairs(objs) do pcall(function() entry.obj:remove() end) end
			player_props[name] = nil
		end
	end
end)

local function apply_form(player)
	local meta = player:get_meta()
	if meta:get_int("pb_rubber") ~= 1 then
		player:set_physics_override({speed = 1, jump = 1, gravity = 1})
		player:set_properties({visual_size = {x = 1, y = 1}, glow = 0})
		set_props(player, nil)
		if mcl_player and mcl_player.player_set_skin then
			pcall(mcl_player.player_set_skin, player, "character.png")
		end
		return
	end
	local f = FORMS[current_form(player)]
	player:set_physics_override({speed = f.speed, jump = f.jump, gravity = f.gravity})
	local armor = f.armor
	if meta:get_int("pb_god") == 1 then armor = 0 end
	player:set_armor_groups({fleshy = armor})
	player:set_properties({
		visual_size = {x = f.sizex or f.size or 1, y = f.sizey or f.size or 1},
		glow = f.glow or 0,
	})
	set_props(player, f.arm)
	if mcl_player and mcl_player.player_set_skin and f.skin then
		pcall(mcl_player.player_set_skin, player, f.skin)
	end
	player:set_nametag_attributes({text = f.title, color = f.tag or "#ffffff"})
end
pb_rubber.refresh = apply_form

local function give_form_weapon(player, f)
	if not f.weapon then return end
	local inv = player:get_inventory()
	if inv and not inv:contains_item("main", f.weapon) then
		inv:add_item("main", f.weapon)
	end
end

local function set_form(player, key)
	local f = FORMS[key]
	if not f then return end
	player:get_meta():set_string("pb_form", key)
	apply_form(player)
	give_form_weapon(player, f)
	minetest.chat_send_player(player:get_player_name(), minetest.colorize("#c060ff",
		S("Form: @1 - @2", f.title, f.desc)))
	if f.skill then
		minetest.chat_send_player(player:get_player_name(), minetest.colorize("#80e0ff",
			S("Skill: @1 - @2", f.skill, f.skill_desc)))
	end
	burst(player:get_pos(), 36)
	minetest.sound_play({name = "pb_boing", gain = 0.7}, {pos = player:get_pos()}, true)
end

function pb_rubber.on_gained(player)
	local inv = player:get_inventory()
	for _, it in ipairs({"pb_rubber:spring_pistol", "pb_rubber:rapid_barrage",
			"pb_rubber:twin_palm", "pb_rubber:rocket_sling", "pb_rubber:axe_drop",
			"pb_rubber:form_switch"}) do
		if inv and not inv:contains_item("main", it) then
			inv:add_item("main", it)
		end
	end
	apply_form(player)
	minetest.sound_play({name = "pb_boing", gain = 0.6}, {to_player = player:get_player_name()}, true)
end

-- ---------- weapons ----------
-- The Spring Pistol: a stretchy long-reach punch (base form weapon)
minetest.register_tool("pb_rubber:spring_pistol", {
	description = S("Spring Pistol") .. "\n" .. minetest.colorize("#aaaaaa", S("A rubber punch that stretches far.")),
	inventory_image = "pb_spring_pistol.png",
	wield_image = "pb_spring_pistol.png",
	range = 7.0,
	tool_capabilities = {
		full_punch_interval = 0.5,
		max_drop_level = 0,
		groupcaps = {
			snappy = {times = {[1] = 2.0, [2] = 1.0, [3] = 0.5}, uses = 0, maxlevel = 1},
			cracky = {times = {[3] = 2.0}, uses = 0, maxlevel = 1},
		},
		damage_groups = {fleshy = 7},
	},
	groups = {weapon = 1},
	on_use = function(itemstack, user, pointed_thing)
		if user and user:is_player() then
			minetest.sound_play({name = "pb_boing", gain = 0.5}, {pos = user:get_pos()}, true)
		end
	end,
})

-- Fleet Form: Jet Fists - a blur of ultra-fast punches
minetest.register_tool("pb_rubber:jet_fists", {
	description = S("Jet Fists") .. "\n" .. minetest.colorize("#aaaaaa", S("A blur of high-speed rubber punches.")),
	inventory_image = "pb_jet_fists.png",
	wield_image = "pb_jet_fists.png",
	range = 3.0,
	tool_capabilities = {
		full_punch_interval = 0.15,
		max_drop_level = 0,
		damage_groups = {fleshy = 5},
	},
	groups = {weapon = 1},
})

-- Ironhide Form: Iron Fists - hardened crushing blows
minetest.register_tool("pb_rubber:iron_fists", {
	description = S("Iron Fists") .. "\n" .. minetest.colorize("#aaaaaa", S("Hardened fists that crush armor.")),
	inventory_image = "pb_iron_fists.png",
	wield_image = "pb_iron_fists.png",
	range = 3.5,
	tool_capabilities = {
		full_punch_interval = 0.6,
		max_drop_level = 0,
		groupcaps = {
			cracky = {times = {[1] = 3.0, [2] = 2.0, [3] = 1.0}, uses = 0, maxlevel = 2},
		},
		damage_groups = {fleshy = 10},
	},
	groups = {weapon = 1},
})

-- Titan Form: Titan Fist - one colossal giant punch
minetest.register_tool("pb_rubber:titan_fist", {
	description = S("Titan Fist") .. "\n" .. minetest.colorize("#aaaaaa", S("A giant fist that lands like a cannonball.")),
	inventory_image = "pb_titan_fist.png",
	wield_image = "pb_titan_fist.png",
	range = 4.5,
	tool_capabilities = {
		full_punch_interval = 1.0,
		max_drop_level = 0,
		groupcaps = {
			cracky = {times = {[1] = 4.0, [2] = 3.0, [3] = 2.0}, uses = 0, maxlevel = 2},
		},
		damage_groups = {fleshy = 17},
	},
	groups = {weapon = 1},
})

-- Coil Form: Coil Lash - a long whip-like strike
minetest.register_tool("pb_rubber:coil_lash", {
	description = S("Coil Lash") .. "\n" .. minetest.colorize("#aaaaaa", S("A long serpentine whip strike.")),
	inventory_image = "pb_coil_lash.png",
	wield_image = "pb_coil_lash.png",
	range = 9.0,
	tool_capabilities = {
		full_punch_interval = 0.3,
		max_drop_level = 0,
		damage_groups = {fleshy = 6},
	},
	groups = {weapon = 1},
})

-- Dawn Form: Dawn Fists - sun-awakened burning blows
minetest.register_tool("pb_rubber:dawn_fists", {
	description = S("Dawn Fists") .. "\n" .. minetest.colorize("#aaaaaa", S("Burning fists of the awakened sun.")),
	inventory_image = "pb_dawn_fists.png",
	wield_image = "pb_dawn_fists.png",
	range = 4.0,
	tool_capabilities = {
		full_punch_interval = 0.35,
		max_drop_level = 0,
		groupcaps = {
			cracky = {times = {[1] = 3.0, [2] = 2.0, [3] = 1.0}, uses = 0, maxlevel = 2},
		},
		damage_groups = {fleshy = 12},
	},
	groups = {weapon = 1},
	on_use = function(itemstack, user, pointed_thing)
		if user and user:is_player() then
			burst(user:get_pos(), 12)
		end
	end,
})

-- ---------- form switcher ----------
local function switch_form(itemstack, user, pointed_thing)
	if not user or not user:is_player() then return end
	local meta = user:get_meta()
	if meta:get_int("pb_rubber") ~= 1 then
		minetest.chat_send_player(user:get_player_name(), S("Only a rubber body can change form."))
		return
	end
	local set = unlocked_set(user)
	local cur = current_form(user)
	local start = 1
	for i, k in ipairs(FORM_ORDER) do if k == cur then start = i end end
	for step = 1, #FORM_ORDER do
		local k = FORM_ORDER[((start + step - 1) % #FORM_ORDER) + 1]
		if set[k] and k ~= cur then
			set_form(user, k)
			return
		end
	end
	minetest.chat_send_player(user:get_player_name(), S("No other form unlocked yet. Follow the quests!"))
end
minetest.register_craftitem("pb_rubber:form_switch", {
	description = S("Rubber Form") .. "\n" .. minetest.colorize("#aaaaaa", S("Use to switch your rubber form.")),
	inventory_image = "pb_stretchberry.png",
	groups = {pb_item = 1},
	on_use = switch_form,
	on_secondary_use = switch_form,
})

-- ---------- active skills (press E / aux1) ----------
local cooldowns = {}

local function use_skill(player)
	local meta = player:get_meta()
	if meta:get_int("pb_rubber") ~= 1 then return end
	local key = current_form(player)
	local f = FORMS[key]
	if not f.skill then return end
	local name = player:get_player_name()
	local now = minetest.get_us_time()
	if cooldowns[name] and cooldowns[name] > now then
		local left = math.ceil((cooldowns[name] - now) / 1000000)
		minetest.chat_send_player(name, minetest.colorize("#aaaaaa",
			S("@1 ready in @2s", f.skill, left)))
		return
	end
	cooldowns[name] = now + f.skill_cd * 1000000
	local dir = player:get_look_dir()
	if key == "normal" then
		add_vel(player, {x = dir.x * 8, y = 2, z = dir.z * 8})
	elseif key == "balloon" then
		add_vel(player, {x = dir.x * 6, y = 13, z = dir.z * 6})
	elseif key == "fleet" then
		add_vel(player, {x = dir.x * 16, y = 1.5, z = dir.z * 16})
	elseif key == "ironhide" then
		aoe(player, 4, 8)
		add_vel(player, {x = 0, y = 3, z = 0})
	elseif key == "titan" then
		aoe(player, 6, 14)
	elseif key == "coil" then
		add_vel(player, {x = dir.x * 22, y = 2, z = dir.z * 22})
	elseif key == "dawn" then
		aoe(player, 7, 12)
		add_vel(player, {x = dir.x * 4, y = 14, z = dir.z * 4})
	end
	minetest.chat_send_player(name, minetest.colorize("#80e0ff", f.skill .. "!"))
	burst(player:get_pos(), 44)
	minetest.sound_play({name = "pb_boing", gain = 0.8}, {pos = player:get_pos()}, true)
end

-- ---------- Deckhand base moves (original names) ----------
minetest.register_tool("pb_rubber:rapid_barrage", {
	description = S("Rapid Barrage") .. "\n" .. minetest.colorize("#aaaaaa", S("A storm of rapid-fire rubber punches.")),
	inventory_image = "pb_rapid_barrage.png",
	wield_image = "pb_rapid_barrage.png",
	range = 3.0,
	tool_capabilities = {
		full_punch_interval = 0.18,
		max_drop_level = 0,
		damage_groups = {fleshy = 3},
	},
	groups = {weapon = 1},
	on_use = function(itemstack, user, pointed_thing)
		if user and user:is_player() then
			minetest.sound_play({name = "pb_boing", gain = 0.4}, {pos = user:get_pos()}, true)
		end
	end,
})

local function item_ready(name, key, cd)
	local now = minetest.get_us_time()
	local k = name .. ":" .. key
	if cooldowns[k] and cooldowns[k] > now then
		minetest.chat_send_player(name, minetest.colorize("#aaaaaa",
			S("Ready in @1s", math.ceil((cooldowns[k] - now) / 1000000))))
		return false
	end
	cooldowns[k] = now + cd * 1000000
	return true
end

-- Double-arm blast that launches the target skyward
minetest.register_craftitem("pb_rubber:twin_palm", {
	description = S("Twin Palm Blast") .. "\n" .. minetest.colorize("#aaaaaa", S("Stretch both arms back, then blast the foe skyward.")),
	inventory_image = "pb_twin_palm.png",
	groups = {pb_item = 1},
	on_use = function(itemstack, user, pointed_thing)
		if not user or not user:is_player() then return end
		if user:get_meta():get_int("pb_rubber") ~= 1 then return end
		local name = user:get_player_name()
		if not item_ready(name, "twin_palm", 8) then return end
		local pos = user:get_pos()
		local dir = user:get_look_dir()
		local best, bd = nil, 4.5
		for _, obj in ipairs(minetest.get_objects_inside_radius(pos, 4.5)) do
			if obj ~= user then
				local ent = obj:get_luaentity()
				if ent and ent.name and ent.name ~= "__builtin:item" then
					local d = vector.distance(pos, obj:get_pos())
					if d < bd then best, bd = obj, d end
				end
			end
		end
		if best then
			best:punch(user, 1.0, {full_punch_interval = 1.0, damage_groups = {fleshy = 9}})
			add_vel(best, {x = dir.x * 8, y = 12, z = dir.z * 8})
			minetest.chat_send_player(name, minetest.colorize("#80e0ff", S("Twin Palm Blast!")))
			burst(best:get_pos(), 30)
		else
			cooldowns[name .. ":twin_palm"] = nil
			minetest.chat_send_player(name, S("No target in reach."))
		end
	end,
})

-- Slingshot yourself through the air to travel fast
minetest.register_craftitem("pb_rubber:rocket_sling", {
	description = S("Rocket Slingshot") .. "\n" .. minetest.colorize("#aaaaaa", S("Grip, stretch, and launch yourself like a rocket.")),
	inventory_image = "pb_rocket_sling.png",
	groups = {pb_item = 1},
	on_use = function(itemstack, user, pointed_thing)
		if not user or not user:is_player() then return end
		if user:get_meta():get_int("pb_rubber") ~= 1 then return end
		local name = user:get_player_name()
		if not item_ready(name, "rocket_sling", 10) then return end
		local dir = user:get_look_dir()
		add_vel(user, {x = dir.x * 22, y = math.max(dir.y * 22, 6), z = dir.z * 22})
		minetest.chat_send_player(name, minetest.colorize("#80e0ff", S("Rocket Slingshot!")))
		burst(user:get_pos(), 24)
	end,
})

-- Leap up and bring a stretched leg down like a falling axe
minetest.register_craftitem("pb_rubber:axe_drop", {
	description = S("Battle-Axe Drop") .. "\n" .. minetest.colorize("#aaaaaa", S("Leap up, then bring a stretched leg down like a falling axe.")),
	inventory_image = "pb_axe_drop.png",
	groups = {pb_item = 1},
	on_use = function(itemstack, user, pointed_thing)
		if not user or not user:is_player() then return end
		if user:get_meta():get_int("pb_rubber") ~= 1 then return end
		local name = user:get_player_name()
		if not item_ready(name, "axe_drop", 12) then return end
		add_vel(user, {x = 0, y = 10, z = 0})
		minetest.chat_send_player(name, minetest.colorize("#80e0ff", S("Battle-Axe Drop!")))
		minetest.after(0.8, function()
			local p = minetest.get_player_by_name(name)
			if p then
				aoe(p, 3.5, 8)
				burst(p:get_pos(), 40)
				minetest.sound_play({name = "pb_boing", gain = 0.8}, {pos = p:get_pos()}, true)
			end
		end)
	end,
})

-- ---------- form statue (for lineups and decoration) ----------
minetest.register_entity("pb_rubber:form_statue", {
	initial_properties = {
		physical = false,
		collide_with_objects = false,
		pointable = true,
		visual = "mesh",
		mesh = "mcl_armor_character.b3d",
		textures = {"pb_skin_deckhand.png"},
		visual_size = {x = 1, y = 1},
		nametag = "Deckhand Form",
		nametag_color = "#ffffff",
	},
	_form = "normal",
	on_activate = function(self, staticdata)
		local d = minetest.deserialize(staticdata or "")
		if d and d.form and FORMS[d.form] then self._form = d.form end
		local f = FORMS[self._form] or FORMS.normal
		self.object:set_properties({
			textures = {f.skin or "character.png"},
			nametag = f.title,
			nametag_color = f.tag or "#ffffff",
			visual_size = {x = f.sizex or f.size or 1, y = f.sizey or f.size or 1},
			glow = f.glow or 0,
		})
		self.object:set_animation({x = 0, y = 79}, 30, 0)
		if f.aura then
			local obj = self.object
			local function tick()
				local ok, pos = pcall(function() return obj:get_pos() end)
				if not ok or not pos then return end
				spawn_aura_at(pos, f.aura, f.size or 1)
				minetest.after(0.35, tick)
			end
			minetest.after(0.2, tick)
		end
	end,
	get_staticdata = function(self)
		return minetest.serialize({form = self._form})
	end,
	on_punch = function(self, puncher)
		if puncher and puncher:is_player() then
			burst(self.object:get_pos(), 16)
			self.object:remove()
		end
	end,
})

minetest.register_chatcommand("formlineup", {
	description = S("Line up statues of all rubber forms in front of you"),
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false end
		local pos = player:get_pos()
		local dir = player:get_look_dir()
		local yaw
		if player.get_look_horizontal then
			yaw = player:get_look_horizontal()
		else
			yaw = player:get_look_yaw() - math.pi / 2
		end
		local face_yaw = yaw + math.pi
		local fx, fz = dir.x, dir.z
		local side = {x = -fz, y = 0, z = fx}
		local center = {x = pos.x + fx * 9, y = pos.y, z = pos.z + fz * 9}
		for i, k in ipairs(FORM_ORDER) do
			local off = (i - (#FORM_ORDER + 1) / 2) * 2.6
			local p = {x = center.x + side.x * off, y = center.y, z = center.z + side.z * off}
			local obj = minetest.add_entity({x = p.x, y = p.y + 0.5, z = p.z},
				"pb_rubber:form_statue", minetest.serialize({form = k}))
			if obj then
				obj:set_yaw(face_yaw)
				local f = FORMS[k]
				if f and f.arm then
					pb_rubber.spawn_props({x = p.x, y = p.y + 0.5, z = p.z}, face_yaw, f.arm, f.size or 1)
				end
			end
		end
		minetest.chat_send_player(name, S("The crew poses for a portrait! (punch statues to remove)"))
		return true
	end,
})

-- ---------- other sea-fruit buffs (simple timed effects) ----------
local buffs = {}
function pb_rubber.on_fruit(player, effect)
	local name = player:get_player_name()
	if effect == "speed" then
		player:set_physics_override({speed = 1.6})
		buffs[name] = true
		minetest.after(30, function()
			local p = minetest.get_player_by_name(name)
			if p then apply_form(p); buffs[name] = nil end
		end)
		minetest.chat_send_player(name, S("Lightning legs! +speed for 30s"))
	elseif effect == "strength" then
		player:set_hp(math.min(player:get_hp() + 10, player:get_properties().hp_max or 20))
		minetest.chat_send_player(name, S("Beast vigor! You feel tougher."))
	elseif effect == "water" then
		player:set_breath(11)
		minetest.chat_send_player(name, S("Tide lungs! Breath restored."))
	elseif effect == "blink" then
		local dir = player:get_look_dir()
		local pos = player:get_pos()
		local t = vector.add(pos, vector.multiply(dir, 12))
		t.y = t.y + 2
		player:set_pos(t)
		minetest.chat_send_player(name, S("Flash step!"))
	elseif effect == "magma" or effect == "fire_resist" then
		player:set_hp(math.min(player:get_hp() + 4, player:get_properties().hp_max or 20))
		minetest.chat_send_player(name, S("Inner fire! You feel warm."))
	elseif effect == "freeze" or effect == "vanish" then
		player:set_physics_override({speed = 1.2})
		minetest.after(20, function()
			local p = minetest.get_player_by_name(name)
			if p then apply_form(p) end
		end)
		minetest.chat_send_player(name, S("Cold mist! +speed for 20s"))
	end
end

-- ---------- engine bookkeeping ----------
minetest.register_on_joinplayer(function(player)
	minetest.after(1, function()
		if player and player:is_player() then apply_form(player) end
	end)
end)
minetest.register_on_respawnplayer(function(player)
	minetest.after(1, function()
		if player and player:is_player() then apply_form(player) end
	end)
	return true
end)

-- The sea rejects rubber bodies: swimming hurts (like the legend).
-- Also polls the aux1 (E) key for form skills, and keeps the form aura glowing.
local timer = 0
local aura_timer = 0
minetest.register_globalstep(function(dtime)
	for _, player in ipairs(minetest.get_connected_players()) do
		if player:get_player_control().aux1 then
			use_skill(player)
		end
	end
	aura_timer = aura_timer + dtime
	if aura_timer >= 0.9 then
		aura_timer = 0
		for _, player in ipairs(minetest.get_connected_players()) do
			local meta = player:get_meta()
			if meta:get_int("pb_rubber") == 1 then
				local f = FORMS[current_form(player)]
				if f.skin and mcl_player and mcl_player.player_set_skin then
					pcall(mcl_player.player_set_skin, player, f.skin)
				end
				if f.aura then
					local pos = player:get_pos()
					minetest.add_particlespawner({
						amount = 6, time = 1.0,
						minpos = {x = pos.x - 0.4, y = pos.y + 0.1, z = pos.z - 0.4},
						maxpos = {x = pos.x + 0.4, y = pos.y + 1.8, z = pos.z + 0.4},
						minvel = {x = 0, y = 0.8, z = 0}, maxvel = {x = 0, y = 1.6, z = 0},
						minacc = {x = 0, y = 0.5, z = 0}, maxacc = {x = 0, y = 0.5, z = 0},
						minexptime = 0.6, maxexptime = 1.2,
						minsize = 1.5, maxsize = 3,
						collisiondetection = false,
						texture = f.aura,
						glow = 8,
					})
				end
			end
		end
	end
	timer = timer + dtime
	if timer < 2 then return end
	timer = 0
	for _, player in ipairs(minetest.get_connected_players()) do
		local meta = player:get_meta()
		if meta:get_int("pb_rubber") == 1 then
			local pos = player:get_pos()
			local node = minetest.get_node(pos)
			if node.name:find("water") then
				player:set_hp(player:get_hp() - 2, {type = "node_damage", node = node.name})
				minetest.chat_send_player(player:get_player_name(),
					minetest.colorize("#60c0ff", S("The sea drains your strength! Get out!")))
			end
		end
	end
end)

minetest.log("action", "[pb_rubber] loaded (six forms, skins, statues)")
