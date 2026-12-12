/*================================================================================

	-----------------------------------------
	-*- [ZP] SP and EXP: Human Rewards -*-
	-----------------------------------------

	Humans earn SP (ability points) from damage dealt to zombies, and EXP
	from zombie kills, as shown in the reference trailer. VIP needs less
	damage per SP. Level-ups, SP spending and the EXP curve are not written,
	see TODO.md.

================================================================================*/

#include <amxmodx>
#include <hamsandwich>
#include <zp50_core>

// Values from the trailer. VIP flag and EXP per kill are guesses.
#define SP_DAMAGE 300.0
#define SP_DAMAGE_VIP 280.0
#define EXP_PER_KILL 32

// ponytail: SP and EXP live in memory and reset on disconnect. Save to a file when they must persist.
new Float:g_damage[33]
new g_sp[33]
new g_exp[33]

new cvar_vip_flag
new g_hud_popup, g_hud_status

public plugin_init()
{
	register_plugin("[ZP] SP and EXP: Human Rewards", "1.0", "TIG")

	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage_Post", 1)
	// Pre hook, so the victim is still a zombie when the kill is counted
	RegisterHam(Ham_Killed, "player", "fw_Killed_Pre")

	register_clcmd("say /vip", "cmd_vip")
	register_clcmd("say_team /vip", "cmd_vip")

	cvar_vip_flag = register_cvar("zp_sp_vip_flag", "t") // ponytail: VIP flag is a guess, set it to your server's flag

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
}

bool:is_vip(id)
{
	new flag[8]
	get_pcvar_string(cvar_vip_flag, flag, charsmax(flag))
	return (get_user_flags(id) & read_flags(flag)) != 0
}

public fw_TakeDamage_Post(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (damage <= 0.0 || !is_user_connected(attacker) || attacker == victim)
		return HAM_IGNORED

	// Only humans hitting zombies earn SP
	if (zp_core_is_zombie(attacker) || !zp_core_is_zombie(victim))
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
	if (!is_user_connected(attacker) || attacker == victim)
		return HAM_IGNORED

	// Only humans killing zombies earn EXP
	if (zp_core_is_zombie(attacker) || !zp_core_is_zombie(victim))
		return HAM_IGNORED

	g_exp[attacker] += EXP_PER_KILL

	set_hudmessage(255, 255, 0, -1.0, 0.45, 0, 0.0, 1.5, 0.1, 0.1)
	ShowSyncHudMsg(attacker, g_hud_popup, "+%d EXP", EXP_PER_KILL)
	show_status(attacker)

	return HAM_IGNORED
}

show_status(id)
{
	set_hudmessage(255, 255, 0, 0.75, 0.90, 0, 0.0, 3.0, 0.0, 0.0)
	ShowSyncHudMsg(id, g_hud_status, "SP : %d^nEXP : %d", g_sp[id], g_exp[id])
}

public cmd_vip(id)
{
	client_print(id, print_chat, "[TIG] %d damage per SP, VIP %d damage per SP.", floatround(SP_DAMAGE), floatround(SP_DAMAGE_VIP))
	return PLUGIN_HANDLED
}
