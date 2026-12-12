/*================================================================================

	---------------------------------
	-*- [ZP] Class: Hunter -*-
	---------------------------------

	Hunter zombie from TODO.md: 400 HP. Jumping and wall climbing are not
	written here. A leap class exists in stock ZP (zp50_leap), but it is
	global, so it is not wired in yet.

================================================================================*/

#include <amxmodx>
#include <zp50_class_zombie>

#define HUNTER_HEALTH 400
#define HUNTER_SPEED 1.0
#define HUNTER_GRAVITY 1.0

new const zclass_name[] = "Hunter"
new const zclass_info[] = "400 HP, jumps and climbs"

new g_zclass_hunter

public plugin_init()
{
	register_plugin("[ZP] Class: Hunter", "1.0", "TIG")
}

public plugin_precache()
{
	g_zclass_hunter = zp_class_zombie_register(zclass_name, zclass_info, HUNTER_HEALTH, HUNTER_SPEED, HUNTER_GRAVITY)
}
