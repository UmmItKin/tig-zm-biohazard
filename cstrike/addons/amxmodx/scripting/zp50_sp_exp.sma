/*================================================================================

	-----------------------------------------
	-*- [ZP] SP, EXP, Level and Shop -*-
	-----------------------------------------

	Humans earn SP (ability points) from damage dealt to zombies, and EXP and
	levels from zombie kills, as shown in the reference trailer. SP buys ATK
	(/upgrade), a timed strong potion (/potion) and 999 AP (/armor).
	Items marked guess are guesses, see TODO.md.

================================================================================*/

#include <amxmodx>
#include <fun>
#include <hamsandwich>
#include <zp50_core>

// Values from the trailer. Lines marked guess are not in the trailer.
#define SP_DAMAGE 300.0      // trailer
#define SP_DAMAGE_VIP 280.0  // trailer
#define ARMOR_TARGET 999     // trailer: "back to 999 AP"
#define POTION_TIME 3600     // trailer: "1 hour"
#define EXP_PER_KILL 32      // guess: one trailer kill showed +32
#define EXP_CURVE 16.25      // guess: cap = 16.25 * level^2, fits trailer levels 44, 51, 148
#define UPGRADE_COST 1       // guess
#define UPGRADE_ATK 1        // guess: +1% ATK per upgrade
#define POTION_COST 20       // guess
#define POTION_MULT 1.5      // guess
#define ARMOR_COST 50        // guess

// ponytail: all state lives in memory and resets on disconnect. Save to a file when it must persist.
new Float:g_damage[33]
new g_sp[33]
new g_exp[33]
new g_level[33]
new g_atk[33]
new g_potion_until[33]

new cvar_vip_flag
new g_hud_popup, g_hud_status

public plugin_init()
{
	register_plugin("[ZP] SP, EXP, Level and Shop", "1.0", "TIG")

	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage_Pre")
	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage_Post", 1)
	// Pre hook, so the victim is still a zombie when the kill is counted
	RegisterHam(Ham_Killed, "player", "fw_Killed_Pre")

	register_clcmd("say /vip", "cmd_vip")
	register_clcmd("say /upgrade", "cmd_upgrade")
	register_clcmd("say /potion", "cmd_potion")
	register_clcmd("say /armor", "cmd_armor")

	cvar_vip_flag = register_cvar("zp_sp_vip_flag", "t") // guess: VIP flag, set it to your server's flag

	g_hud_popup = CreateHudSyncObj()
	g_hud_status = CreateHudSyncObj()
}

public client_putinserver(id)
{
	reset_player(id)
}

public client_disconnected(id)
{
	reset_player(id)
}

reset_player(id)
{
	g_damage[id] = 0.0
	g_sp[id] = 0
	g_exp[id] = 0
	g_level[id] = 1
	g_atk[id] = 0
	g_potion_until[id] = 0
}

bool:is_vip(id)
{
	new flag[8]
	get_pcvar_string(cvar_vip_flag, flag, charsmax(flag))
	return (get_user_flags(id) & read_flags(flag)) != 0
}

// Humans attacking zombies only
bool:is_human_hits_zombie(attacker, victim)
{
	return is_user_connected(attacker) && attacker != victim && !zp_core_is_zombie(attacker) && zp_core_is_zombie(victim)
}

public fw_TakeDamage_Pre(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (!is_human_hits_zombie(attacker, victim))
		return HAM_IGNORED

	new Float:mult = (100.0 + float(g_atk[attacker] * UPGRADE_ATK)) / 100.0
	if (g_potion_until[attacker] > get_systime())
		mult *= POTION_MULT

	SetHamParamFloat(4, damage * mult)
	return HAM_HANDLED
}

public fw_TakeDamage_Post(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (damage <= 0.0 || !is_human_hits_zombie(attacker, victim))
		return HAM_IGNORED

	new Float:per_sp = is_vip(attacker) ? SP_DAMAGE_VIP : SP_DAMAGE
	g_damage[attacker] += damage

	new gained
	while (g_damage[attacker] >= per_sp)
	{
		g_damage[attacker] -= per_sp
		g_sp[attacker]++
		gained++
	}

	if (gained)
	{
		set_hudmessage(255, 255, 0, -1.0, 0.40, 0, 0.0, 1.5, 0.1, 0.1)
		ShowSyncHudMsg(attacker, g_hud_popup, "Get SP")
		show_status(attacker)
	}

	return HAM_IGNORED
}

public fw_Killed_Pre(victim, attacker, shouldgib)
{
	if (!is_human_hits_zombie(attacker, victim))
		return HAM_IGNORED

	add_exp(attacker, EXP_PER_KILL)

	set_hudmessage(255, 255, 0, -1.0, 0.45, 0, 0.0, 1.5, 0.1, 0.1)
	ShowSyncHudMsg(attacker, g_hud_popup, "+%d EXP", EXP_PER_KILL)
	show_status(attacker)

	return HAM_IGNORED
}

// EXP needed to finish a level. Progress resets on each level-up.
exp_cap(level)
{
	return floatround(EXP_CURVE * float(level) * float(level))
}

add_exp(id, amount)
{
	g_exp[id] += amount

	while (g_exp[id] >= exp_cap(g_level[id]))
	{
		g_exp[id] -= exp_cap(g_level[id])
		g_level[id]++

		set_hudmessage(255, 255, 0, -1.0, 0.35, 0, 0.0, 2.0, 0.1, 0.1)
		ShowSyncHudMsg(id, g_hud_popup, "LEVEL UP: %d", g_level[id])
	}
}

show_status(id)
{
	set_hudmessage(255, 255, 0, 0.60, 0.88, 0, 0.0, 3.0, 0.0, 0.0)
	ShowSyncHudMsg(id, g_hud_status, "HP: %d | SP: %d | ATK: %d%%^nLevel: %d | EXP: %d/%d", get_user_health(id), g_sp[id], 100 + g_atk[id] * UPGRADE_ATK, g_level[id], g_exp[id], exp_cap(g_level[id]))
}

// Trailer format: [商城] name 購買了 item
shop_announce(id, const item[])
{
	new name[32]
	get_user_name(id, name, charsmax(name))
	client_print(0, print_chat, "[商城] %s 購買了 %s", name, item)
}

public cmd_vip(id)
{
	// Trailer's SP rule, in its own words
	client_print(id, print_chat, "[系統提示] 造成 %d 點傷害能獲得 1 SP (VIP 只需造成 %d 點傷害)", floatround(SP_DAMAGE), floatround(SP_DAMAGE_VIP))
	return PLUGIN_HANDLED
}

public cmd_upgrade(id)
{
	if (g_sp[id] < UPGRADE_COST)
	{
		client_print(id, print_chat, "[TIG] /upgrade costs %d SP.", UPGRADE_COST)
		return PLUGIN_HANDLED
	}

	g_sp[id] -= UPGRADE_COST
	g_atk[id]++
	show_status(id)
	return PLUGIN_HANDLED
}

public cmd_potion(id)
{
	if (g_sp[id] < POTION_COST)
	{
		client_print(id, print_chat, "[TIG] /potion costs %d SP.", POTION_COST)
		return PLUGIN_HANDLED
	}

	g_sp[id] -= POTION_COST
	g_potion_until[id] = max(g_potion_until[id], get_systime()) + POTION_TIME
	shop_announce(id, "強力聚水 (1小時)")
	show_status(id)
	return PLUGIN_HANDLED
}

public cmd_armor(id)
{
	if (g_sp[id] < ARMOR_COST)
	{
		client_print(id, print_chat, "[TIG] /armor costs %d SP.", ARMOR_COST)
		return PLUGIN_HANDLED
	}

	g_sp[id] -= ARMOR_COST
	set_user_armor(id, ARMOR_TARGET)
	shop_announce(id, "重回 999 AP")
	show_status(id)
	return PLUGIN_HANDLED
}
