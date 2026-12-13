/*================================================================================

	-------------------------------------------------
	-*- [ZP] Human: Knife Knockback & Fall Sound -*-
	-------------------------------------------------

	From TODO.md: a fall that hurts plays a pain sound, and the knife's right
	click knocks back the zombie in front. Distance, push strength and the
	fall sound file are guesses.

================================================================================*/

#include <amxmodx>
#include <fakemeta>
#include <fakemeta_util>
#include <hamsandwich>
#include <zp50_core>

#define DMG_FALL_BIT (1<<5)      // engine DMG_FALL
#define KNIFE_RANGE 64.0         // guess
#define KNIFE_KNOCKBACK 400.0    // guess

// ponytail: stock CS fall sound, swap in a TIG sound file when one exists
new const sound_fall[] = "player/pl_fallpain3.wav"

public plugin_precache()
{
	precache_sound(sound_fall)
}

public plugin_init()
{
	register_plugin("[ZP] Human: Knife Knockback & Fall Sound", "1.0", "TIG")

	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage_Post", 1)
	RegisterHam(Ham_Weapon_SecondaryAttack, "weapon_knife", "fw_KnifeSecondary")
}

public fw_TakeDamage_Post(victim, inflictor, attacker, Float:damage, damage_type)
{
	if (damage > 0.0 && (damage_type & DMG_FALL_BIT) && is_user_alive(victim) && !zp_core_is_zombie(victim))
		emit_sound(victim, CHAN_VOICE, sound_fall, 1.0, ATTN_NORM, 0, PITCH_NORM)

	return HAM_IGNORED
}

// Right click with a knife: knock back the zombie in front instead of stabbing
public fw_KnifeSecondary(ent)
{
	new id = pev(ent, pev_owner)
	if (!is_user_alive(id) || zp_core_is_zombie(id))
		return HAM_IGNORED

	new Float:origin[3], Float:end[3], Float:dir[3]

	pev(id, pev_origin, origin)
	origin[2] += 16.0 // roughly eye height
	velocity_by_aim(id, floatround(KNIFE_RANGE), dir)
	for (new i = 0; i < 3; i++)
		end[i] = origin[i] + dir[i]

	new tr = create_tr2()
	engfunc(EngFunc_TraceLine, origin, end, DONT_IGNORE_MONSTERS, id, tr)

	new hit
	get_tr2(tr, TR_pHit, hit)
	free_tr2(tr)

	if (is_user_alive(hit) && zp_core_is_zombie(hit))
	{
		velocity_by_aim(id, floatround(KNIFE_KNOCKBACK), dir)
		set_pev(hit, pev_velocity, dir)
	}

	return HAM_SUPERCEDE
}
