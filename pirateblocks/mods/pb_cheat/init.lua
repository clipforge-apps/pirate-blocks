-- Pirate Blocks: cheat menu, locked behind a secret code (original content)
local S = minetest.get_translator("pb_cheat")

local CODE = "crown42"

local function unlocked(player)
	return player:get_meta():get_int("pb_cheats") == 1
end

local function deny(name)
	minetest.chat_send_player(name, minetest.colorize("#ff8080",
		S("Locked. Only the true Pirate King knows the code. (/unlock <code>)")))
end

local function menu(name)
	local fs = "size[6,10.4]" ..
		"label[0.3,0.2;Pirate Blocks - Cheat Menu]" ..
		"button[0.3,0.8;5.4,0.8;fly;Toggle Fly]" ..
		"button[0.3,1.7;5.4,0.8;noclip;Toggle Noclip]" ..
		"button[0.3,2.6;5.4,0.8;fast;Toggle Fast]" ..
		"button[0.3,3.5;5.4,0.8;god;Toggle God Mode]" ..
		"button[0.3,4.4;5.4,0.8;heal;Full Heal]" ..
		"button[0.3,5.3;5.4,0.8;day;Set Time: Day]" ..
		"button[0.3,6.2;5.4,0.8;give;Give 10 Diamonds]" ..
		"button[0.3,7.1;5.4,0.8;fruits;Give ALL Sea-Fruits]" ..
		"button[0.3,8.0;5.4,0.8;forms;Unlock ALL Rubber Forms]" ..
		"button[0.3,8.9;5.4,0.8;camp;Teleport to Camp]" ..
		"button[0.3,9.8;5.4,0.8;skip;Skip Current Quest]"
	minetest.show_formspec(name, "pb_cheat:menu", fs)
end

local FRUITS = {"stretchberry", "flamefruit", "frostfruit", "thunderfruit",
	"tidefruit", "beastfruit", "smokefruit", "magmafruit", "flashfruit"}

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "pb_cheat:menu" then return end
	local name = player:get_player_name()
	if not unlocked(player) then deny(name) return end
	local privs = minetest.get_player_privs(name)
	if fields.fly then
		privs.fly = not privs.fly or nil
		if privs.fly == false then privs.fly = nil end
		minetest.set_player_privs(name, privs)
		minetest.chat_send_player(name, "Fly: " .. tostring(privs.fly == true))
	elseif fields.noclip then
		privs.noclip = not privs.noclip or nil
		if privs.noclip == false then privs.noclip = nil end
		minetest.set_player_privs(name, privs)
		minetest.chat_send_player(name, "Noclip: " .. tostring(privs.noclip == true))
	elseif fields.fast then
		privs.fast = not privs.fast or nil
		if privs.fast == false then privs.fast = nil end
		minetest.set_player_privs(name, privs)
		minetest.chat_send_player(name, "Fast: " .. tostring(privs.fast == true))
	elseif fields.god then
		local meta = player:get_meta()
		meta:set_int("pb_god", meta:get_int("pb_god") == 1 and 0 or 1)
		if pb_rubber and pb_rubber.refresh then pb_rubber.refresh(player) end
		minetest.chat_send_player(name, "God mode: " .. tostring(meta:get_int("pb_god") == 1))
	elseif fields.heal then
		player:set_hp(player:get_properties().hp_max or 20)
		player:set_breath(11)
		minetest.chat_send_player(name, "Healed!")
	elseif fields.day then
		minetest.set_timeofday(0.35)
		minetest.chat_send_player(name, "Time set to day.")
	elseif fields.give then
		player:get_inventory():add_item("main", "mcl_core:diamond 10")
		minetest.chat_send_player(name, "+10 diamonds")
	elseif fields.fruits then
		local inv = player:get_inventory()
		for _, f in ipairs(FRUITS) do inv:add_item("main", "pb_fruits:" .. f) end
		minetest.chat_send_player(name, "+1 of every sea-fruit")
	elseif fields.forms then
		if pb_rubber and pb_rubber.unlock_all then
			pb_rubber.unlock_all(player)
			minetest.chat_send_player(name, "All rubber forms unlocked!")
		end
	elseif fields.camp then
		if pb_story and pb_story.camp then
			player:set_pos(vector.add(pb_story.camp, {x = 0, y = 2, z = 3}))
			minetest.chat_send_player(name, "Back at camp.")
		else
			minetest.chat_send_player(name, "No camp yet - start a new world first.")
		end
	elseif fields.skip then
		local meta = player:get_meta()
		local q = meta:get_int("pb_quest") + 1
		meta:set_int("pb_quest", q)
		if pb_story and pb_story["on_quest_" .. q] then pb_story["on_quest_" .. q](player) end
		minetest.chat_send_player(name, "Skipped to quest " .. q .. ".")
	end
end)

minetest.register_chatcommand("cheat", {
	description = S("Open the Pirate Blocks cheat menu"),
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false end
		if not unlocked(player) then deny(name) return true end
		menu(name)
		return true
	end,
})

minetest.register_chatcommand("unlock", {
	params = "<code>",
	description = S("Unlock the cheat menu with the secret code"),
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false end
		param = (param or ""):gsub("%s+", "")
		if param == CODE then
			player:get_meta():set_int("pb_cheats", 1)
			minetest.chat_send_player(name, minetest.colorize("#ffe040",
				S("The First Crown accepts you. Cheat menu unlocked! (/cheat)")))
			minetest.sound_play({name = "pb_quest", gain = 0.7}, {to_player = name}, true)
		else
			minetest.chat_send_player(name, minetest.colorize("#ff8080", S("Wrong code.")))
		end
		return true
	end,
})

minetest.log("action", "[pb_cheat] loaded (code-locked)")
