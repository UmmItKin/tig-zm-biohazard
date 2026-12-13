/*================================================================================

	---------------------------------------------
	-*- [ZP] Hunter: Jump High & Wall Climb -*-
	---------------------------------------------

	Hunter zombie (TODO.md): jumps high and climbs walls. Jump is a vertical
	speed boost on the ground, wall climb is a vertical speed while jump is
	held next to a wall. Numbers are guesses.

================================================================================*/

#include <amxmodx>
#include <fakemeta>
#include <fakemeta_util>
#include <zp50_core>
#include <zp50_class_zombie>

#define HUNTER_JUMP_SPEED 600.0   // guess
#define HUNTER_CLIMB_SPEED 250.0  // guess
#define HUNTER_WALL_RANGE 32.0    // guess

new g_zclass_hunter
new g_jumped[33]

public plugin_init()
{
	register_plugin("[ZP] Hunter: Jump & Wall Climb", "1.0", "TIG")

	register_forward(FM_PlayerPreThink, "fw_PreThink")
	register_forward(FM_PlayerPostThink, "fw_PostThink")
}

// Classes are registered in plugin_precache of the class plugins, so look them up here
public plugin_cfg()
{
	g_zclass_hunter = zp_class_zombie_get_id("Hunter")
}

bool:is_hunter(id)
{
	return is_user_alive(id) && zp_core_is_zombie(id) && zp_class_zombie_get_current(id) == g_zclass_hunter
}

// A wall is within HUNTER_WALL_RANGE in front of the player
bool:wall_ahead(id)
{
	new Float:origin[3], Float:dir[3], Float:end[3]

	pev(id, pev_origin, origin)
	velocity_by_aim(id, floatround(HUNTER_WALL_RANGE), dir)
	for (new i = 0; i < 3; i++)
		end[i] = origin[i] + dir[i]

	new tr = create_tr2()
	engfunc(EngFunc_TraceLine, origin, end, IGNORE_MONSTERS, id, tr)

	new Float:fraction
	get_tr2(tr, TR_flFraction, fraction)
	free_tr2(tr)

	return fraction < 1.0
}

public fw_PreThink(id)
{
	g_jumped[id] = 0

	if (!is_hunter(id) || !(pev(id, pev_button) & IN_JUMP))
		return FMRES_IGNORED

	// Jump starts from the ground. PostThink boosts it after the engine's own jump speed.
	if (pev(id, pev_flags) & FL_ONGROUND)
		g_jumped[id] = 1

	return FMRES_IGNORED
}

public fw_PostThink(id)
{
	if (!is_hunter(id))
		return FMRES_IGNORED

	new Float:vel[3]
	pev(id, pev_velocity, vel)

	if (g_jumped[id])
	{
		vel[2] = HUNTER_JUMP_SPEED
		set_pev(id, pev_velocity, vel)
		g_jumped[id] = 0
	}
	else if ((pev(id, pev_button) & IN_JUMP) && !(pev(id, pev_flags) & FL_ONGROUND) && wall_ahead(id))
	{
		vel[2] = HUNTER_CLIMB_SPEED
		set_pev(id, pev_velocity, vel)
	}

	return FMRES_IGNORED
}
