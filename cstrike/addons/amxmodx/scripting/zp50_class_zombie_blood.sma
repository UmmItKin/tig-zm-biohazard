/*================================================================================

	---------------------------------
	-*- [ZP] Class: Blood Zombie -*-
	---------------------------------

	Blood zombie from TODO.md: lots of HP, 800 HP. Speed and gravity are
	stock-normal placeholders.

================================================================================*/

#include <amxmodx>
#include <zp50_class_zombie>

#define BLOOD_HEALTH 800
#define BLOOD_SPEED 1.0
#define BLOOD_GRAVITY 1.0

new const zclass_name[] = "Blood Zombie"
new const zclass_info[] = "800 HP"

new g_zclass_blood

public plugin_init()
{
	register_plugin("[ZP] Class: Blood Zombie", "1.0", "TIG")
}

public plugin_precache()
{
	g_zclass_blood = zp_class_zombie_register(zclass_name, zclass_info, BLOOD_HEALTH, BLOOD_SPEED, BLOOD_GRAVITY)
}
