/*================================================================================

	-------------------------------------------
	-*- [ZP] Class: G-Virus Monster (G-3) -*-
	-------------------------------------------

	G-3 stage of the G-line (RE2) zombie. Final form, entered from G-2 below
	1000 HP. HP drain x3 and the death-at-zero-HP rule are not written yet,
	see TODO.md.

================================================================================*/

#include <amxmodx>
#include <zp50_class_zombie>

// ponytail: TODO gives no HP for G-3, 500 is a placeholder. Tune it.
#define GVIRUS3_HEALTH 500
#define GVIRUS3_SPEED 1.0
#define GVIRUS3_GRAVITY 1.0

new const zclass_name[] = "G-Virus Monster G-3"
new const zclass_info[] = "G-3 stage"

new g_zclass_gvirus3

public plugin_init()
{
	register_plugin("[ZP] Class: G-Virus Monster G-3", "1.0", "TIG")
}

public plugin_precache()
{
	g_zclass_gvirus3 = zp_class_zombie_register(zclass_name, zclass_info, GVIRUS3_HEALTH, GVIRUS3_SPEED, GVIRUS3_GRAVITY)
}
