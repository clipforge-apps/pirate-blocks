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
		skin = "pb_skin_deckhand.png", tag = "#e8e8e8", size = 1.0, glow = 0, arm = "deckhand",
		aura = {tex = "pb_aura_white.png", amount = 3, size = 2.0, glow = 5, vy = 0.5, spread = 0.6},
		skill = "Rubber Snap", skill_desc = "snap forward in a blink (press E)",
		skill_cd = 4,
	},
	balloon = {
		title = "Balloon Form",
		desc = "Inflated like a balloon: huge bouncy jumps, slow gentle falls.",
		speed = 1.25, jump = 1.6, gravity = 0.4, armor = 60,
		size = 1.5, sizex = 1.55, sizey = 1.4, glow = 3, dur = 15,
		weak = {speed = 0.8, secs = 8, why = "recovery"},
		skin = "pb_skin_balloon.png", tag = "#9fdcff", arm = "balloon",
		aura = {tex = "pb_aura_bubble.png", amount = 5, size = 3.4, glow = 8, vy = 0.7, spread = 1.0},
		skill = "Compressed Cannon", skill_desc = "compress, then fire a 45-damage cannon punch that knocks foes 4 blocks back (press E)",
		skill_cd = 20,
	},
	fleet = {
		title = "Fleet Form",
		desc = "Blood pumping hot: blistering speed and a vanishing dash.",
		speed = 1.65, jump = 1.3, gravity = 1, armor = 68, size = 0.9, glow = 8, arm = "fleet", dur = 12,
		skin = "pb_skin_fleet.png", tag = "#ff5a4a",
		aura = {tex = "pb_aura_red.png", amount = 7, size = 3.0, glow = 13, vy = 1.8, spread = 0.7},
		weapon = "pb_rubber:jet_fists",
		skill = "Rapid Barrage", skill_desc = "five blood-hot punches, 8 damage each (press E)",
		skill_cd = 12,
	},
	ironhide = {
		title = "Ironhide Form",
		desc = "Rubber hardened like armor plate: crushing fists, heavy guard.",
		speed = 0.65, jump = 0.95, gravity = 1, armor = 95,
		size = 1.18, sizex = 1.8, sizey = 1.2, glow = 5, arm = "ironhide", dur = 10,
		skin = "pb_skin_ironhide.png", tag = "#b8c2d4",
		aura = {tex = "pb_aura_iron.png", amount = 6, size = 2.6, glow = 10, vy = 0.8, spread = 1.1},
		weapon = "pb_rubber:iron_fists",
		skill = "Rebound Fortress", skill_desc = "take the hit, then release a 35-damage shockwave (press E)",
		skill_cd = 22,
	},
	titan = {
		title = "Titan Form",
		desc = "Giant-sized fists: slow, but every blow lands like a cannon.",
		speed = 0.75, jump = 0.9, gravity = 1, armor = 50,
		size = 1.75, sizex = 1.6, sizey = 1.75, glow = 5, arm = "titan", dur = 8,
		weak = {speed = 0.5, secs = 4, why = "shrunk"},
		skin = "pb_skin_titan.png", tag = "#ffa040",
		aura = {tex = "pb_aura_ember.png", amount = 9, size = 3.4, glow = 13, vy = 1.2, spread = 1.3},
		weapon = "pb_rubber:titan_fist",
		skill = "Titan Slam", skill_desc = "7-block giant-fist slam: 38 damage and 3 blocks of knockback (press E)",
		skill_cd = 18,
	},
	coil = {
		title = "Coil Form",
		desc = "Serpent style: whip-fast, long-reach strikes and a viper dash.",
		speed = 1.9, jump = 1.25, gravity = 0.9, armor = 45,
		size = 1.05, sizex = 0.95, sizey = 1.1, glow = 7, arm = "coil", dur = 12,
		skin = "pb_skin_coil.png", tag = "#78f090",
		aura = {tex = "pb_aura_violet.png", amount = 6, size = 2.8, glow = 12, vy = 1.0, spread = 0.9},
		weapon = "pb_rubber:coil_lash",
		skill = "Serpent Rush", skill_desc = "three curving whip punches, 20 damage each (press E)",
		skill_cd = 18,
	},
	dawn = {
		title = "Dawn Form",
		desc = "Sun-awakened rubber: glowing, swift and mighty. The Pirate King's peak.",
		speed = 1.7, jump = 1.6, gravity = 0.9, armor = 30,
		size = 1.3, sizex = 1.3, sizey = 1.3, glow = 15, arm = "dawn", dur = 12,
		weak = {speed = 0.6, secs = 15, why = "exhausted"},
		skin = "pb_skin_dawn.png", tag = "#ffe27a",
		aura = {tex = "pb_aura_dawn.png", amount = 12, size = 3.8, glow = 15, vy = 1.5, spread = 1.2},
		weapon = "pb_rubber:dawn_fists",
		skill = "World Bounce", skill_desc = "rubberize the ground for 6 blocks: 40 damage and foes bounce away (press E)",
		skill_cd = 35,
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

-- shove everything around the player outward (used by the heavy forms)
local function knock(player, radius, power)
	local pos = player:get_pos()
	for _, obj in ipairs(minetest.get_objects_inside_radius(pos, radius)) do
		if obj ~= player then
			local ent = obj:get_luaentity()
			if ent and ent.name and ent.name ~= "__builtin:item" then
				local d = vector.direction(pos, obj:get_pos())
				add_vel(obj, {x = d.x * power, y = power * 0.5, z = d.z * power})
			end
		end
	end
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
	local set = {}
	if raw == "" then
		-- a fresh save starts with every form available, so a new player can
		-- try all of them without finishing the story first
		for k in pairs(FORMS) do set[k] = true end
		return set
	end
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
	if pb_rubber.refresh_form_items then
		minetest.after(0.5, function()
			if player and player:is_player() then pb_rubber.refresh_form_items(player) end
		end)
	end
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
-- prop boxes are placed in world units (blocks) relative to the model centre
local SIDE = 0.5
local function box(tex, sx, sy, sz, wx, wy, wz)
	return {tex = tex, side = wx / SIDE, fwd = wz, up = wy,
		size = {x = sx, y = sy, z = sz}}
end

-- a ring of puffs: fluffy collar / cloud hair
local CLOUD_TEX = {"cloud", "cloud_b", "cloud_c", "cloud_b"}

local function ring(tex, n, r, up, s, jit, a0)
	local out = {}
	a0 = a0 or 0
	for i = 1, n do
		local a = a0 + (i - 1) / n * math.pi * 2
		local t = tex
		if tex == "cloud" then t = CLOUD_TEX[(i - 1) % #CLOUD_TEX + 1] end
		local k = 0.82 + 0.28 * ((i * 37) % 7) / 7
		out[#out + 1] = box(t, s * k, s * 0.8 * k, s * k,
			math.sin(a) * r, up + (jit or 0) * math.sin(i * 1.9),
			math.cos(a) * r)
	end
	return out
end

-- rising steam: puffs stacked upward, each bigger than the last, drifting
local function steam(x, y0, y1, z, n, s0, grow, spread)
	local out = {}
	n = n or 5
	for i = 1, n do
		local f = (n > 1) and ((i - 1) / (n - 1)) or 0
		local sz = s0 * (1 + (grow or 0.45) * f)
		local dx = math.sin(i * 2.3) * (spread or 0.06) * (0.25 + f)
		local dz = math.cos(i * 1.7) * (spread or 0.06) * (0.25 + f)
		out[#out + 1] = box(CLOUD_TEX[(i - 1) % #CLOUD_TEX + 1], sz, sz * 0.88, sz,
			x + dx, y0 + (y1 - y0) * f, z + dz)
	end
	return out
end

local function mirror(list)
	local out = {}
	for _, b in ipairs(list) do
		out[#out + 1] = b
		local m = {tex = b.tex, side = -b.side, fwd = b.fwd, up = b.up,
			size = {x = b.size.x, y = b.size.y, z = b.size.z}}
		out[#out + 1] = m
	end
	return out
end

local PROPS = {}

PROPS.deckhand = {
	box("hat", 0.86, 0.06, 0.86, 0, 1.60, 0.02),
	box("hat", 0.42, 0.18, 0.42, 0, 1.70, 0.02),
}

-- blue bounce form: soft white cloth collar at the shoulders
do
	local list = ring("collar", 8, 0.36, 0.94, 0.20, 0.03)
	for _, c in ipairs({{0.28, -0.16}, {-0.28, -0.16}, {0.0, -0.30}, {0.30, 0.16}, {-0.30, 0.16}}) do
		for _, b in ipairs(steam(c[1], 1.02, 1.78, c[2], 6, 0.16, 0.45, 0.10)) do
			list[#list + 1] = b
		end
	end
	PROPS.balloon = list
end

-- giant fist form: a normal arm that swells at the wrist into a huge fist
do
	local t = {
		-- shoulder + upper arm
		box("titan", 0.40, 0.34, 0.40, 0.34, 1.26, 0.04),
		box("titan", 0.30, 0.36, 0.30, 0.46, 1.00, 0.06),
		-- the swelling: each segment bigger than the one before it
		box("titan", 0.38, 0.32, 0.38, 0.58, 0.92, 0.08),
		box("titan", 0.50, 0.40, 0.48, 0.72, 0.94, 0.10),
		box("titan", 0.62, 0.48, 0.58, 0.88, 0.98, 0.11),
		-- the fist itself
		box("titan", 0.92, 0.80, 0.86, 1.14, 1.02, 0.12),
		-- stepped corners so the fist reads round, not like a crate
		box("titan", 0.70, 0.12, 0.66, 1.14, 1.46, 0.12),
		box("titan", 0.66, 0.14, 0.62, 1.14, 0.58, 0.12),
		box("titan", 0.12, 0.56, 0.60, 1.62, 1.02, 0.12),
		box("titan", 0.20, 0.26, 0.20, 0.70, 0.94, -0.16),   -- thumb
		-- knuckles across the front of the fist
		box("titan", 0.16, 0.16, 0.16, 0.98, 1.26, 0.42),
		box("titan", 0.16, 0.16, 0.16, 1.12, 1.26, 0.44),
		box("titan", 0.16, 0.16, 0.16, 1.26, 1.24, 0.44),
		box("titan", 0.14, 0.14, 0.14, 1.38, 1.22, 0.42),
		-- shoulder pads so the silhouette stays wide
		box("titan", 0.34, 0.24, 0.34, 0.32, 1.30, 0.02),
		box("titan", 0.34, 0.24, 0.34, -0.32, 1.26, 0.02),
		-- steam off the swollen wrist
	}
	PROPS.titan = t
end

-- one per-limb body: boxes that enclose the player mesh so the form is built
-- from real cuboids instead of a reskinned humanoid
local function body(p, sx, sy)
	sx = sx or 1
	sy = sy or 1
	local function b(tex, w, h, d, x, y, z)
		return box(tex, w * sx, h * sy, d * sx, x * sx, y * sy, z * sx)
	end
	return {
		-- legs
		b(p.pants, 0.34, 0.48, 0.34, 0.16, 0.56, 0.00),
		b(p.pants, 0.34, 0.48, 0.34, -0.16, 0.56, 0.00),
		b(p.skin, 0.30, 0.42, 0.30, 0.16, 0.22, 0.00),
		b(p.skin, 0.30, 0.42, 0.30, -0.16, 0.22, 0.00),
		b(p.boot, 0.34, 0.16, 0.40, 0.16, 0.05, 0.02),
		b(p.boot, 0.34, 0.16, 0.40, -0.16, 0.05, 0.02),
		-- torso
		b(p.cloth, 0.64, 0.66, 0.38, 0.00, 1.18, 0.00),
		b(p.chest, 0.36, 0.40, 0.03, 0.00, 1.26, 0.20),
		b(p.trim, 0.68, 0.12, 0.40, 0.00, 1.52, 0.00),
		-- head
		b(p.skin, 0.50, 0.50, 0.48, 0.00, 1.82, 0.00),
		b(p.face, 0.40, 0.32, 0.02, 0.00, 1.82, 0.25),
		-- hair
		b(p.hair, 0.58, 0.20, 0.54, 0.00, 2.08, -0.02),
		b(p.hair, 0.18, 0.24, 0.18, 0.17, 2.18, 0.00),
		b(p.hair, 0.18, 0.24, 0.18, -0.17, 2.18, 0.00),
		b(p.hair, 0.50, 0.12, 0.12, 0.00, 1.98, 0.26),
		b(p.hair, 0.54, 0.28, 0.14, 0.00, 1.94, -0.26),
		-- arms
		b(p.metal, 0.32, 0.26, 0.34, 0.46, 1.50, 0.00),
		b(p.metal, 0.32, 0.26, 0.34, -0.46, 1.50, 0.00),
		b(p.skin, 0.32, 0.42, 0.32, 0.48, 1.20, 0.00),
		b(p.skin, 0.32, 0.42, 0.32, -0.48, 1.20, 0.00),
		b(p.skin, 0.34, 0.38, 0.34, 0.50, 0.86, 0.00),
		b(p.skin, 0.34, 0.38, 0.34, -0.50, 0.86, 0.00),
	}
end
pb_rubber_body = body

-- per-form part textures generated from the spec palettes
local function pal(f)
	return {
		skin = "pb_b_" .. f .. "_skin.png", hair = "pb_b_" .. f .. "_hair.png",
		cloth = "pb_b_" .. f .. "_cloth.png", pants = "pb_b_" .. f .. "_pants.png",
		boot = "pb_b_" .. f .. "_boot.png", metal = "pb_b_" .. f .. "_metal.png",
		trim = "pb_b_" .. f .. "_trim.png",
		face = "pb_b_" .. f .. "_face.png",
		chest = "pb_b_" .. f .. "_chest.png",
	}
end

pb_rubber.box_forms = {}
local function add_body(key, sx, sy)
	pb_rubber.box_forms[key] = true
	local list = PROPS[key] or {}
	local b = body(pal(key), sx, sy)
	for i = #b, 1, -1 do table.insert(list, 1, b[i]) end
	PROPS[key] = list
end



-- spiky hair for the dark-haired power forms
local function hair()
	return {
		box("hair", 0.28, 0.30, 0.28, 0.00, 1.82, 0.00),
		box("hair", 0.20, 0.24, 0.20, 0.18, 1.74, -0.02),
		box("hair", 0.20, 0.24, 0.20, -0.18, 1.74, -0.02),
		box("hair", 0.18, 0.20, 0.18, 0.10, 1.66, -0.20),
		box("hair", 0.18, 0.20, 0.18, -0.10, 1.66, -0.20),
		box("hair", 0.36, 0.12, 0.14, 0.00, 1.62, 0.22),
	}
end

-- armoured form: three-segment plated arms, fluffy collar, wrist clouds
do
	local arm = {
		box("plate", 0.38, 0.30, 0.38, 0.40, 1.22, 0.06),
		box("iron", 0.34, 0.40, 0.34, 0.46, 0.94, 0.10),
		box("iron", 0.40, 0.34, 0.40, 0.50, 0.62, 0.10),
		box("iron", 0.32, 0.24, 0.32, 0.50, 0.42, 0.12),
	}
	local list = mirror(arm)
	-- steam rising off the shoulders and the back of the neck
	local cols = {
		{0.00, -0.30}, {0.26, -0.26}, {-0.26, -0.26},
		{0.40, -0.02}, {-0.40, -0.02},
	}
	for _, c in ipairs(cols) do
		for _, b in ipairs(steam(c[1], 1.44, 2.02, c[2], 6, 0.17, 0.5, 0.10)) do
			list[#list + 1] = b
		end
	end
	-- steam off the wrists
	for _, b in ipairs(steam(0.50, 0.44, 0.80, 0.12, 5, 0.13, 0.4, 0.05)) do list[#list + 1] = b end
	for _, b in ipairs(steam(-0.50, 0.44, 0.80, 0.12, 5, 0.13, 0.4, 0.05)) do list[#list + 1] = b end
	for _, h in ipairs(hair()) do list[#list + 1] = h end
	PROPS.ironhide = list
end

-- green coil form: collar, shoulder plates, spiky hair
do
	local list = {}
	for i = 1, 8 do
		local a = (i - 1) / 8 * math.pi * 2
		for _, b in ipairs(steam(math.sin(a) * 0.34, 1.24, 1.86, math.cos(a) * 0.34, 5, 0.14, 0.45, 0.09)) do
			list[#list + 1] = b
		end
	end
	list[#list + 1] = box("plate", 0.34, 0.26, 0.34, 0.40, 1.10, 0.06)
	list[#list + 1] = box("plate", 0.34, 0.26, 0.34, -0.40, 1.10, 0.06)
	for _, h in ipairs(hair()) do list[#list + 1] = h end
	PROPS.coil = list
end

-- fleet and titan keep the spiky hair too
do
	local list = hair()
	list[#list + 1] = box("plate", 0.32, 0.24, 0.32, 0.34, 1.22, 0.04)
	list[#list + 1] = box("plate", 0.32, 0.24, 0.32, -0.34, 1.22, 0.04)
	PROPS.fleet = list
end

-- final form: cloud hair built from eight puffs plus upward spikes
do
	local list = {
		box("cloud", 0.40, 0.34, 0.40, 0.00, 1.90, -0.04),
		box("cloud", 0.34, 0.28, 0.34, 0.24, 1.86, -0.02),
		box("cloud", 0.34, 0.28, 0.34, -0.24, 1.86, -0.02),
		box("cloud", 0.30, 0.24, 0.30, 0.30, 1.78, 0.10),
		box("cloud", 0.30, 0.24, 0.30, -0.30, 1.78, 0.10),
		box("cloud", 0.34, 0.28, 0.34, 0.00, 1.80, -0.26),
		box("cloud", 0.28, 0.22, 0.28, 0.20, 1.72, -0.24),
		box("cloud", 0.28, 0.22, 0.28, -0.20, 1.72, -0.24),
		box("cloud", 0.24, 0.24, 0.24, 0.00, 2.10, 0.00),
		box("cloud", 0.20, 0.20, 0.20, 0.14, 2.02, -0.06),
		box("cloud", 0.20, 0.20, 0.20, -0.14, 2.02, -0.06),

	}
	for _, c in ipairs({{0.42, -0.10}, {-0.42, -0.10}, {0.26, -0.30}, {-0.26, -0.30}}) do
		for _, b in ipairs(steam(c[1], 1.18, 1.92, c[2], 6, 0.15, 0.45, 0.10)) do
			list[#list + 1] = b
		end
	end
	PROPS.dawn = list
end

-- bodies are attached after every prop set exists (order matters)
for _, spec in ipairs({
	{"deckhand", 0.95, 0.95}, {"balloon", 1.05, 0.98}, {"fleet", 0.92, 0.95},
	{"ironhide", 1.12, 1.0}, {"coil", 0.95, 1.02}, {"dawn", 1.02, 1.0},
}) do
	add_body(spec[1], spec[2], spec[3])
end

local PROP_TEX = {
	hat = "pb_hat.png",
	collar = "pb_collar.png",
	titan = {"pb_fist_titan_top.png", "pb_fist_titan_side.png",
		"pb_fist_titan_side.png", "pb_fist_titan_side.png",
		"pb_fist_titan_side.png", "pb_fist_titan.png"},
	iron = "pb_fist_iron.png",
	plate = "pb_plate.png",
	hair = "pb_hair.png",
	skin = "pb_part_skin.png",
	phair = "pb_part_hair.png",
	pvest = "pb_part_vest.png",
	ppants = "pb_part_pants.png",
	pboot = "pb_part_boot.png",
	pmetal = "pb_part_metal.png",
	ptrim = "pb_part_trim.png",
	cloud = "pb_cloud.png",
	cloud_b = "pb_cloud_b.png",
	cloud_c = "pb_cloud_c.png",
}

-- Calibrated against the engine: the player model faces (-sin yaw, cos yaw),
-- so right is (cos yaw, sin yaw).
local function prop_world_pos(pos, yaw, size, prop)
	local fx, fz = -math.sin(yaw), math.cos(yaw)
	local rx, rz = fz, -fx
	local side = SIDE * size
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
		local key = staticdata or ""
		-- a key in PROP_TEX resolves to its texture; anything else is used as a
		-- raw texture filename (body parts pass their own file names)
		local tex = PROP_TEX[key]
		if not tex then
			if key ~= "" then tex = key else tex = PROP_TEX.titan end
		end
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
	local w = pb_rubber.weak and pb_rubber.weak[player:get_player_name()]
	local spd = f.speed
	if w and w.expires and w.expires > minetest.get_us_time() then spd = spd * w.speed end
	player:set_physics_override({speed = spd, jump = f.jump, gravity = f.gravity})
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
	local nm = player:get_player_name()
	pb_rubber.switch_lock = pb_rubber.switch_lock or {}
	local lock = pb_rubber.switch_lock[nm]
	if key ~= "normal" and key ~= current_form(player) and lock and lock > minetest.get_us_time() then
		minetest.chat_send_player(nm, minetest.colorize("#ff9060",
			S("Still settling from the last switch (@1s)", math.ceil((lock - minetest.get_us_time()) / 1000000))))
		return
	end
	if key ~= "normal" and key ~= current_form(player) then
		pb_rubber.switch_lock[nm] = minetest.get_us_time() + 3 * 1000000
	end
	local rc = pb_rubber.form_recharge and pb_rubber.form_recharge[nm]
	if key ~= "normal" and rc and rc > minetest.get_us_time() then
		minetest.chat_send_player(nm, minetest.colorize("#ff9060",
			S("Recharging, @1s left", math.ceil((rc - minetest.get_us_time()) / 1000000))))
		return
	end
	if pb_rubber.form_end then
		local dur = f.dur or pb_rubber.FORM_DURATION or 90
		pb_rubber.form_end[nm] = (key ~= "normal") and (minetest.get_us_time() + dur * 1000000) or nil
		if key ~= "normal" then pb_rubber.form_recharge[nm] = nil end
	end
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
-- big touch-friendly form picker (works with the phone's on-screen buttons)
local function show_form_menu(player)
	local name = player:get_player_name()
	local set = unlocked_set(player)
	local cur = current_form(player)
	local fs = {"formspec_version[6]", "size[9.5,7.4]",
		"label[0.5,0.6;Choose your form]"}
	local i = 0
	for _, k in ipairs(FORM_ORDER) do
		local f = FORMS[k]
		local x = 0.6 + (i % 3) * 3.0
		local y = 1.2 + math.floor(i / 3) * 1.7
		local label = f.title
		if k == cur then
			label = f.title .. " *"
		elseif not set[k] then
			label = "Locked"
		end
		fs[#fs + 1] = ("button[%.2f,%.2f;2.8,1.4;form_%s;%s]"):format(x, y, k, label)
		i = i + 1
	end
	fs[#fs + 1] = "button_exit[3.2,6.4;3.0,0.9;close;Close]"
	minetest.show_formspec(name, "pb_rubber:forms", table.concat(fs))
end

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "pb_rubber:forms" then return end
	for k in pairs(FORMS) do
		if fields["form_" .. k] then
			if unlocked_set(player)[k] then
				set_form(player, k)
			else
				minetest.chat_send_player(player:get_player_name(),
					S("That form is still locked. Follow the quests!"))
			end
			return true
		end
	end
	return false
end)

minetest.register_chatcommand("forms", {
	description = S("Open the form picker"),
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if player then show_form_menu(player) end
		return true
	end,
})

minetest.register_craftitem("pb_rubber:form_switch", {
	description = S("Rubber Form") .. "\n" .. minetest.colorize("#aaaaaa", S("Use to switch your rubber form.")),
	inventory_image = "pb_stretchberry.png",
	groups = {pb_item = 1},
	on_use = function(itemstack, user, pointed_thing)
		if user and user:is_player() then
			local set = unlocked_set(user)
			local start = 1
			for i, k in ipairs(FORM_ORDER) do if k == current_form(user) then start = i end end
			for off = 1, #FORM_ORDER do
				local k = FORM_ORDER[(start - 1 + off) % #FORM_ORDER + 1]
				if set[k] then set_form(user, k) break end
			end
		end
	end,
	on_secondary_use = switch_form,
})

-- ---------- active skills (press E / aux1) ----------
local cooldowns = {}
local cd_notice = {}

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
		-- one reminder per second at most, so a held or repeated press cannot
		-- flood the chat with the same line
		cd_notice[name] = cd_notice[name] or {}
		local last = cd_notice[name][f.skill] or 0
		if now - last > 900000 then
			cd_notice[name][f.skill] = now
			minetest.chat_send_player(name, minetest.colorize("#aaaaaa",
				S("@1 ready in @2s", f.skill, left)))
		end
		return
	end
	cooldowns[name] = now + f.skill_cd * 1000000
	local dir = player:get_look_dir()
	if key == "normal" then
		add_vel(player, {x = dir.x * 8, y = 2, z = dir.z * 8})
	elseif key == "fleet" then
		-- Rapid Barrage: five blood-hot punches, 8 damage each
		for i = 1, 5 do aoe(player, 3.5, 8) end
		add_vel(player, {x = dir.x * 6, y = 1.5, z = dir.z * 6})
	elseif key == "titan" then
		-- Titan Slam: 7-block reach, 38 damage, 3 blocks of knockback
		aoe(player, 7, 38)
		knock(player, 7, 3)
	elseif key == "ironhide" then
		-- Rebound Fortress: absorb, then a 35-damage shockwave
		aoe(player, 6, 35)
		knock(player, 6, 2)
		add_vel(player, {x = 0, y = 2, z = 0})
	elseif key == "balloon" then
		-- Compressed Cannon: 45 damage, 4 blocks of knockback
		aoe(player, 7, 45)
		knock(player, 7, 4)
		add_vel(player, {x = dir.x * 4, y = 6, z = dir.z * 4})
	elseif key == "coil" then
		-- Serpent Rush: three curving punches, 20 damage each
		for i = 1, 3 do aoe(player, 6, 20) end
		add_vel(player, {x = dir.x * 14, y = 2, z = dir.z * 14})
	elseif key == "dawn" then
		-- World Bounce: rubberize the ground, 40 damage, foes bounce away
		aoe(player, 6, 40)
		knock(player, 6, 5)
		add_vel(player, {x = dir.x * 4, y = 10, z = dir.z * 4})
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
		local tex = f.skin or "character.png"
		if f.arm and pb_rubber.box_forms and pb_rubber.box_forms[f.arm] then
			tex = "pb_skin_blank.png"
		end
		self.object:set_properties({
			textures = {tex},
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
		local center = {x = pos.x + fx * 5.5, y = pos.y, z = pos.z + fz * 5.5}
		for i, k in ipairs(FORM_ORDER) do
			local off = (i - (#FORM_ORDER + 1) / 2) * 1.8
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
-- aux1 is a held control: act only on the press, never on every server step
local aux_held = {}
minetest.register_globalstep(function(dtime)
	for _, player in ipairs(minetest.get_connected_players()) do
		local nm = player:get_player_name()
		local down = player:get_player_control().aux1 and true or false
		if down and not aux_held[nm] then
			-- one control, one job: no form active means aux1 applies the
			-- selected form item, an active form means aux1 fires its skill
			if player:get_meta():get_int("pb_rubber") == 1 then
				use_skill(player)
			else
				local inv = player:get_inventory()
				local stack = inv and inv:get_stack("main", player:get_wield_index())
				local inm = stack and stack:get_name() or ""
				if inm:sub(1, 15) == "pb_rubber:form_" then
					local k = inm:sub(16)
					if k == "switch" then
						local set = unlocked_set(player)
						local start = 1
						for i, kk in ipairs(FORM_ORDER) do if kk == current_form(player) then start = i end end
						for off = 1, #FORM_ORDER do
							local kk = FORM_ORDER[(start - 1 + off) % #FORM_ORDER + 1]
							if set[kk] then set_form(player, kk) break end
						end
					elseif FORMS[k] then
						set_form(player, k)
					end
				end
			end
		end
		aux_held[nm] = down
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
				if f.aura and f.aura.tex then
					local pos = player:get_pos()
					local aura = f.aura
					local asize = aura.size or 2
					minetest.add_particlespawner({
						amount = aura.amount or 6, time = 1.0,
						minpos = {x = pos.x - 0.4, y = pos.y + 0.1, z = pos.z - 0.4},
						maxpos = {x = pos.x + 0.4, y = pos.y + 1.8, z = pos.z + 0.4},
						minvel = {x = 0, y = aura.vy or 0.8, z = 0}, maxvel = {x = 0, y = (aura.vy or 0.8) * 2, z = 0},
						minacc = {x = 0, y = 0.5, z = 0}, maxacc = {x = 0, y = 0.5, z = 0},
						minexptime = 0.6, maxexptime = 1.2,
						minsize = asize * 0.75, maxsize = asize * 1.5,
						collisiondetection = false,
						texture = aura.tex,
						glow = aura.glow or 8,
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

-- One hotbar item per form: the hotbar becomes a row of tappable form icons.
local function refresh_form_items(player)
	local inv = player:get_inventory()
	if not inv then return end
	local set = unlocked_set(player)
	local main = inv:get_list("main")
	for i, st in ipairs(main) do
		local n = st:get_name()
		if n:sub(1, 15) == "pb_rubber:form_" and n ~= "pb_rubber:form_switch" then
			local k = n:sub(16)
			if not set[k] then inv:set_stack("main", i, ItemStack("")) end
		end
	end
	for _, k in ipairs(FORM_ORDER) do
		if set[k] and not inv:contains_item("main", "pb_rubber:form_" .. k) then
			inv:add_item("main", "pb_rubber:form_" .. k)
		end
	end
end
pb_rubber.refresh_form_items = refresh_form_items

for _, k in ipairs(FORM_ORDER) do
	local fk = FORMS[k]
	minetest.register_craftitem("pb_rubber:form_" .. k, {
		description = fk.title,
		inventory_image = "pb_ficon_" .. k .. ".png",
		groups = {pb_item = 1, not_in_creative_inventory = 1},
		on_use = function(itemstack, user, pointed_thing)
			if not user or not user:is_player() then return end
			if unlocked_set(user)[k] then
				set_form(user, k)
			else
				minetest.chat_send_player(player and user:get_player_name() or "",
					S("That form is still locked. Follow the quests!"))
			end
		end,
	})
end

minetest.register_on_joinplayer(function(player)
	minetest.after(2.0, function()
		if player and player:is_player() then refresh_form_items(player) end
	end)
end)

-- ===== always-visible HUD: hearts, meat, cloud timer =====
pb_rubber.FORM_DURATION = 90
pb_rubber.FORM_RECHARGE = 20
pb_rubber.form_end = pb_rubber.form_end or {}
pb_rubber.form_recharge = pb_rubber.form_recharge or {}
local pb_hud = {}

local GAP = 25

local function hud_init(player)
	local name = player:get_player_name()
	if pb_hud[name] then return pb_hud[name] end
	local h = {hearts = {}, meat = {}, clouds = {}, last = {}}
	local function add(tex, x, y)
		return player:hud_add({type = "image", position = {x = 0.5, y = 1.0},
			alignment = {x = 0, y = 1}, offset = {x = x, y = y},
			text = tex, scale = {x = 1, y = 1}, z_index = 60})
	end
	h.cloudbg = add("pb_icon_cloudbg.png", -4, -116)
	for i = 1, 10 do
		h.hearts[i] = add("pb_icon_heart.png", -GAP * 10 - 6 + (i - 1) * GAP, -88)
		h.meat[i] = add("pb_icon_meat.png", 6 + (i - 1) * GAP, -88)
		h.clouds[i] = add("pb_icon_blank.png", -GAP * 5 + (i - 1) * GAP, -118)
	end
	h.label = player:hud_add({type = "text", position = {x = 0.5, y = 1.0},
		alignment = {x = 0, y = 1}, offset = {x = 0, y = -142},
		number = 0xfff0d0, text = ""})
	pb_hud[name] = h
	return h
end

local function hud_update(player)
	local name = player:get_player_name()
	local h = hud_init(player)
	local now = minetest.get_us_time()
	local key = current_form(player)

	if key ~= "normal" and pb_rubber.form_end[name] and now > pb_rubber.form_end[name] then
		local ended = FORMS[key]
		pb_rubber.form_end[name] = nil
		pb_rubber.form_recharge[name] = now + pb_rubber.FORM_RECHARGE * 1000000
		pb_rubber.weak = pb_rubber.weak or {}
		if ended and ended.weak then
			pb_rubber.weak[name] = {speed = ended.weak.speed, expires = now + ended.weak.secs * 1000000}
			minetest.chat_send_player(name, minetest.colorize("#ff9060",
				S("The form left you @1: slowed for @2s.", ended.weak.why, ended.weak.secs)))
		end
		set_form(player, "normal")
		minetest.chat_send_player(name, minetest.colorize("#ff9060",
			S("Your form ran out. Recharging for @1s.", pb_rubber.FORM_RECHARGE)))
		key = current_form(player)
	end

	-- clear the post-form weakness once it has run its course
	local wk = pb_rubber.weak and pb_rubber.weak[name]
	if wk and wk.expires and now > wk.expires then
		pb_rubber.weak[name] = nil
		apply_form(player)
	end

	-- hearts: 1 heart = 2 hp
	local hp = math.max(0, player:get_hp())
	for i = 1, 10 do
		local v = hp - (i - 1) * 2
		local tex = v >= 2 and "pb_icon_heart.png" or (v >= 1 and "pb_icon_heart_half.png" or "pb_icon_heart_empty.png")
		if h.last["h" .. i] ~= tex then
			h.last["h" .. i] = tex
			player:hud_change(h.hearts[i], "text", tex)
		end
	end

	-- meat: hunger 0..20
	local food = 20
	if mcl_hunger and mcl_hunger.get_hunger then
		local ok, v = pcall(mcl_hunger.get_hunger, player)
		if ok and type(v) == "number" then food = v end
	end
	for i = 1, 10 do
		local v = food - (i - 1) * 2
		local tex = v >= 2 and "pb_icon_meat.png" or (v >= 1 and "pb_icon_meat_half.png" or "pb_icon_meat_empty.png")
		if h.last["m" .. i] ~= tex then
			h.last["m" .. i] = tex
			player:hud_change(h.meat[i], "text", tex)
		end
	end

	-- clouds: only while a form is running, one cloud per 10% of the time left
	local frac, label = nil, FORMS[key].title
	if key ~= "normal" and pb_rubber.form_end[name] then
		local left = math.max(0, (pb_rubber.form_end[name] - now) / 1000000)
		frac = left / ((FORMS[key] and FORMS[key].dur) or pb_rubber.FORM_DURATION)
		label = ("%s   %ds"):format(FORMS[key].title, math.ceil(left))
	elseif pb_rubber.form_recharge[name] and pb_rubber.form_recharge[name] > now then
		label = S("Recharging   @1s", math.ceil((pb_rubber.form_recharge[name] - now) / 1000000))
	end
	local shown = frac and math.max(1, math.ceil(frac * 10)) or 0
	for i = 1, 10 do
		local tex = (i <= shown) and "pb_icon_cloud.png" or "pb_icon_blank.png"
		if h.last["c" .. i] ~= tex then
			h.last["c" .. i] = tex
			player:hud_change(h.clouds[i], "text", tex)
		end
	end
	if h.last.label ~= label then
		h.last.label = label
		player:hud_change(h.label, "text", label)
	end
end

minetest.register_on_joinplayer(function(player)
	minetest.after(1.0, function()
		if player and player:is_player() then hud_update(player) end
	end)
end)

minetest.register_globalstep(function(dtime)
	local t = (pb_rubber._hud_t or 0) + dtime
	if t < 0.25 then pb_rubber._hud_t = t return end
	pb_rubber._hud_t = 0
	for _, player in ipairs(minetest.get_connected_players()) do
		hud_update(player)
	end
end)

pb_rubber.set_form = set_form

minetest.register_chatcommand("form", {
	params = "<name>",
	description = S("Switch rubber form (deckhand, balloon, fleet, ironhide, titan, coil, dawn)"),
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false end
		local k = param:lower():gsub("%s", "")
		local map = {deckhand = "normal"}
		k = map[k] or k
		if not FORMS[k] then
			minetest.chat_send_player(name, "forms: " .. table.concat(FORM_ORDER, ", "))
			return true
		end
		set_form(player, k)
		return true
	end,
})

-- /formnext: cycle to the next unlocked form (used by the touch FORM button)
minetest.register_chatcommand("formnext", {
	description = S("Switch to your next unlocked form"),
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false end
		local set = unlocked_set(player)
		local start = 1
		for i, k in ipairs(FORM_ORDER) do if k == current_form(player) then start = i end end
		for off = 1, #FORM_ORDER do
			local k = FORM_ORDER[(start - 1 + off) % #FORM_ORDER + 1]
			if set[k] then set_form(player, k) return true end
		end
		return true
	end,
})
