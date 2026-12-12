/*================================================================================

	-------------------------------------------
	-*- [ZP] Class: G-Virus Monster (G-1) -*-
	-------------------------------------------

	Zombie class for the G-line (RE2) mode, the "G-virus Monster" shown in the
	reference trailer. Only the G-1 entry stage is here. G-2 / G-3 changes,
	the one-hit kill and AP drain are not written yet, see TODO.md.

================================================================================*/

#include <amxmodx>
#include <zp50_class_zombie>

// ponytail: TODO gives only the 1000 HP switch to G-2, so 1500 is a guess. Tune it.
#define GVIRUS_HEALTH 1500
#define GVIRUS_SPEED 1.0
#define GVIRUS_GRAVITY 1.0
#define GVIRUS_KNOCKBACK 1.0

new const zclass_name[] = "G-Virus Monster"
new const zclass_info[] = "G-1 stage"

new g_zclass_gvirus

public plugin_init()
{
	register_plugin("[ZP] Class: G-Virus Monster", "1.0", "TIG")
}

public plugin_precache()
{
	g_zclass_gvirus = zp_class_zombie_register(zclass_name, zclass_info, GVIRUS_HEALTH, GVIRUS_SPEED, GVIRUS_GRAVITY)
	zp_class_zombie_register_kb(g_zclass_gvirus, GVIRUS_KNOCKBACK)
}
