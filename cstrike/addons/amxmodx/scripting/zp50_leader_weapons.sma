/*================================================================================

	---------------------------------------------
	-*- [ZP] Leader Weapons: Leon, Claire & Ada -*-
	---------------------------------------------

	Leon, Claire and Ada spawn with an AK-47 and a Desert Eagle. A Desert Eagle
	hit one-shots every zombie except the first zombie, as the owner asked for.
	Ada's loadout is a guess, the trailer does not show it.

================================================================================*/

#include <amxmodx>
#include <cstrike>
#include <fun>
#include <hamsandwich>
#include <zp50_core>
#include <zp50_class_human>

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

public zp_fw_core_spawn_post(id)
{
	if (zp_core_is_zombie(id) || !is_leader(id))
		return

	give_item(id, "weapon_ak47")
	give_item(id, "weapon_deagle")
}

public fw_TakeDamage_Pre(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (!is_user_alive(attacker) || attacker == victim)
		return HAM_IGNORED

	if (zp_core_is_zombie(attacker) || !zp_core_is_zombie(victim) || zp_core_is_first_zombie(victim))
		return HAM_IGNORED

	if (!is_leader(attacker) || get_user_weapon(attacker) != CSW_DEAGLE)
		return HAM_IGNORED

	// ponytail: damage set to 9999 instead of reading zombie HP. Still kills after ZP zombie defense (0.75): 9999 x 0.75 is far above any zombie HP.
	SetHamParamFloat(4, 9999.0)
	return HAM_HANDLED
}
