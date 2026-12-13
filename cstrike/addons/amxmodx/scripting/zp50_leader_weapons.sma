/*================================================================================

	---------------------------------------------
	-*- [ZP] Leader Weapons: Leon, Claire & Ada -*-
	---------------------------------------------

	Leon, Claire and Ada spawn with an AK-47 and a Desert Eagle. A Desert Eagle
	hit one-shots every zombie except the first zombie, as the owner asked for.
	Leon's ATK is +30% while Ada is within 1 metre. Leon starts with 500 AP,
	Claire with 600 AP (TODO.md). Ada's loadout and AP are guesses.

================================================================================*/

#include <amxmodx>
#include <cstrike>
#include <fun>
#include <hamsandwich>
#include <zp50_core>
#include <zp50_class_human>

#define RE2_RANGE 39.37     // 1 metre in game units
#define RE2_ATK_MULT 1.3    // TODO: ATK +30%
#define LEON_AP 500         // TODO
#define CLAIRE_AP 600       // TODO

new g_hclass_leon, g_hclass_claire, g_hclass_ada

public plugin_init()
{
	register_plugin("[ZP] Leader Weapons", "1.0", "TIG")

	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage_Pre")
}

// Classes are registered in plugin_precache of the class plugins, so look them up here
public plugin_cfg()
{
	g_hclass_leon = zp_class_human_get_id("RPD Leon Kennedy")
	g_hclass_claire = zp_class_human_get_id("Claire Redfield")
	g_hclass_ada = zp_class_human_get_id("Ada Wong")
}

bool:is_leader(id)
{
	new classid = zp_class_human_get_current(id)
	return classid == g_hclass_leon || classid == g_hclass_claire || classid == g_hclass_ada
}

// Ada is alive and within 1 metre of the player
bool:ada_is_near(id)
{
	new players[32], num
	get_players(players, num, "a")

	for (new i = 0; i < num; i++)
	{
		if (zp_core_is_zombie(players[i]) || zp_class_human_get_current(players[i]) != g_hclass_ada)
			continue

		if (entity_range(id, players[i]) <= RE2_RANGE)
			return true
	}

	return false
}

public zp_fw_core_spawn_post(id)
{
	if (zp_core_is_zombie(id) || !is_leader(id))
		return

	give_item(id, "weapon_ak47")
	give_item(id, "weapon_deagle")

	new classid = zp_class_human_get_current(id)
	if (classid == g_hclass_leon)
		set_user_armor(id, LEON_AP)
	else if (classid == g_hclass_claire)
		set_user_armor(id, CLAIRE_AP)
}

public fw_TakeDamage_Pre(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (!is_user_alive(attacker) || attacker == victim)
		return HAM_IGNORED

	if (zp_core_is_zombie(attacker) || !zp_core_is_zombie(victim) || zp_core_is_first_zombie(victim))
		return HAM_IGNORED

	// Leon: ATK +30% while Ada is near
	if (zp_class_human_get_current(attacker) == g_hclass_leon && ada_is_near(attacker))
		SetHamParamFloat(4, damage * RE2_ATK_MULT)

	// Desert Eagle one-shots normal zombies
	if (is_leader(attacker) && get_user_weapon(attacker) == CSW_DEAGLE)
	{
		// ponytail: damage set to 9999 instead of reading zombie HP. Still kills after ZP zombie defense (0.75): 9999 x 0.75 is far above any zombie HP.
		SetHamParamFloat(4, 9999.0)
	}

	return HAM_HANDLED
}
