/*================================================================================

	-------------------------------------------
	-*- [ZP] Class: G-Virus Monster (G-2) -*-
	-------------------------------------------

	G-2 stage of the G-line (RE2) zombie. Entered from G-1 below 1000 HP.
	AP drain x3, the hit-to-convert rule and the models are not written yet,
	see TODO.md.

================================================================================*/

#include <amxmodx>
#include <zp50_class_zombie>

// ponytail: TODO gives no HP for G-2, 1000 is a placeholder. Tune it.
#define GVIRUS2_HEALTH 1000
#define GVIRUS2_SPEED 1.0
#define GVIRUS2_GRAVITY 1.0

new const zclass_name[] = "G-Virus Monster G-2"
new const zclass_info[] = "G-2 stage"

new g_zclass_gvirus2

public plugin_init()
{
	register_plugin("[ZP] Class: G-Virus Monster G-2", "1.0", "TIG")
}

public plugin_precache()
{
	g_zclass_gvirus2 = zp_class_zombie_register(zclass_name, zclass_info, GVIRUS2_HEALTH, GVIRUS2_SPEED, GVIRUS2_GRAVITY)
}
