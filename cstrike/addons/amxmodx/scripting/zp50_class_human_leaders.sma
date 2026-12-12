/*================================================================================

	------------------------------------------
	-*- [ZP] Class: Leaders Leon & Claire -*-
	------------------------------------------

	Human leader classes from TODO.md: Leon 600 HP, Claire 500 HP.
	The reference trailer shows 450 HP on a leader, which matches neither.
	Pistols, grenade ammo and the armor defaults (Leon 500 AP, Claire 600 AP)
	are not set here.

================================================================================*/

#include <amxmodx>
#include <zp50_class_human>

// ponytail: HP from TODO.md; the trailer shows 450 on a leader. Tune it.
#define LEON_HEALTH 600
#define CLAIRE_HEALTH 500
#define LEADER_SPEED 1.0
#define LEADER_GRAVITY 1.0

new const leon_name[] = "RPD Leon Kennedy"
new const leon_info[] = "600 HP, frost/fire/flash"
new const claire_name[] = "Claire Redfield"
new const claire_info[] = "500 HP, frost/fire/flash"

new g_hclass_leon, g_hclass_claire

public plugin_init()
{
	register_plugin("[ZP] Class: Leaders Leon & Claire", "1.0", "TIG")
}

public plugin_precache()
{
	g_hclass_leon = zp_class_human_register(leon_name, leon_info, LEON_HEALTH, LEADER_SPEED, LEADER_GRAVITY)
	g_hclass_claire = zp_class_human_register(claire_name, claire_info, CLAIRE_HEALTH, LEADER_SPEED, LEADER_GRAVITY)
}
