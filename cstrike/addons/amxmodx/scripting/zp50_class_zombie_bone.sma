/*================================================================================

	---------------------------------
	-*- [ZP] Class: Fast Zombie (Bone) -*-
	---------------------------------

	Fast zombie from TODO.md: very fast, 400 HP. TODO gives no speed number,
	1.4 is a placeholder.

================================================================================*/

#include <amxmodx>
#include <zp50_class_zombie>

// ponytail: speed multiplier is a guess (TODO says "very fast"). Tune it.
#define BONE_HEALTH 400
#define BONE_SPEED 1.4
#define BONE_GRAVITY 1.0

new const zclass_name[] = "Fast Zombie (Bone)"
new const zclass_info[] = "400 HP, very fast"

new g_zclass_bone

public plugin_init()
{
	register_plugin("[ZP] Class: Fast Zombie (Bone)", "1.0", "TIG")
}

public plugin_precache()
{
	g_zclass_bone = zp_class_zombie_register(zclass_name, zclass_info, BONE_HEALTH, BONE_SPEED, BONE_GRAVITY)
}
