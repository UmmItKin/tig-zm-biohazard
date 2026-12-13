/*================================================================================

	---------------------------------------------------
	-*- [ZP] Zombie Stages: N-1/N-2 and G-1/G-2/G-3 -*-
	---------------------------------------------------

	Stage rules from TODO.md, done as stat changes (no model swap):
	- Below 1000 HP a zombie moves to the next stage. N-1 -> N-2. G-1 -> G-2 -> G-3.
	- N-2 and G-1: a chance to one-shot a human.
	- G-2: AP damage x3. A human with no AP left is infected on the next hit.
	- G-3: HP damage x3.
	Next-stage HP reset, the chance, and where the multipliers apply are
	guesses. Models, sounds and RPG are not written.

================================================================================*/

#include <amxmodx>
#include <fun>
#include <hamsandwich>
#include <zp50_core>
#include <zp50_class_zombie>
#include <zp50_class_nemesis>

#define STAGE_HP_THRESHOLD 1000.0  // TODO
#define ONESHOT_CHANCE 10          // guess: percent
#define G2_AP_MULT 3.0             // TODO: AP drain x3
#define G3_HP_MULT 3.0             // TODO: HP drain x3

new g_zclass_gvirus
new g_stage[33] // 1 = N-1 or G-1, 2 = N-2 or G-2, 3 = G-3

public plugin_init()
{
	register_plugin("[ZP] Zombie Stages", "1.0", "TIG")

	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage_Pre")
	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage_Post", 1)
}

// Classes are registered in plugin_precache of the class plugins, so look them up here
public plugin_cfg()
{
	g_zclass_gvirus = zp_class_zombie_get_id("G-Virus Monster")
}

public zp_fw_core_infect_post(id, attacker)
{
	g_stage[id] = 1
}

bool:is_nemesis_zombie(id)
{
	return zp_core_is_zombie(id) && zp_class_nemesis_get(id)
}

bool:is_g_zombie(id)
{
	return zp_core_is_zombie(id) && zp_class_zombie_get_current(id) == g_zclass_gvirus
}

// Stage of a zombie that is N-line or G-line; 1 for anyone else
current_stage(id)
{
	return g_stage[id] > 0 ? g_stage[id] : 1
}

public fw_TakeDamage_Pre(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (!is_user_alive(attacker) || attacker == victim)
		return HAM_IGNORED

	if (!zp_core_is_zombie(attacker) || zp_core_is_zombie(victim))
		return HAM_IGNORED

	new stage = current_stage(attacker)

	// N-2 and G-1: chance to one-shot a human
	if (((is_nemesis_zombie(attacker) && stage == 2) || (is_g_zombie(attacker) && stage == 1))
		&& random_num(1, 100) <= ONESHOT_CHANCE)
	{
		SetHamParamFloat(4, 9999.0)
		return HAM_HANDLED
	}

	if (is_g_zombie(attacker))
	{
		if (stage == 2)
			SetHamParamFloat(4, damage * G2_AP_MULT)
		else if (stage == 3)
			SetHamParamFloat(4, damage * G3_HP_MULT)
	}

	return HAM_IGNORED
}

public fw_TakeDamage_Post(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (!is_user_alive(attacker) || attacker == victim)
		return HAM_IGNORED

	if (!zp_core_is_zombie(attacker) || zp_core_is_zombie(victim))
		return HAM_IGNORED

	new bool:nemesis = is_nemesis_zombie(attacker)
	if (!nemesis && !is_g_zombie(attacker))
		return HAM_IGNORED

	// Below 1000 HP: next stage. N-line stops at N-2.
	new max_stage = nemesis ? 2 : 3
	if (float(get_user_health(attacker)) < STAGE_HP_THRESHOLD && current_stage(attacker) < max_stage)
		g_stage[attacker] = current_stage(attacker) + 1

	// G-2: a human with no AP left is infected by the next hit
	if (is_g_zombie(attacker) && current_stage(attacker) == 2 && is_user_alive(victim) && get_user_armor(victim) <= 0)
		zp_core_infect(victim, attacker)

	return HAM_IGNORED
}
