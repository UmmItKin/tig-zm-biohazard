/*================================================================================

	-------------------------------------------
	-*- [ZP] Class Banner (top center) -*-
	-------------------------------------------

	Shows the player's current class name in red at the top center of the
	screen, as in the reference trailer ("免疫者 Leader", "G-virus Monster").

================================================================================*/

#include <amxmodx>
#include <zp50_core>
#include <zp50_class_human>
#include <zp50_class_zombie>

new g_hud_banner

public plugin_init()
{
	register_plugin("[ZP] Class Banner", "1.0", "TIG")

	// Refresh once a second. ponytail: no fade-in, the HUD line is just redrawn.
	set_task(1.0, "show_banners", 0, "", 0, "b")

	g_hud_banner = CreateHudSyncObj()
}

public show_banners()
{
	new players[32], num
	get_players(players, num, "a")

	for (new i = 0; i < num; i++)
		show_banner(players[i])
}

show_banner(id)
{
	new name[32]

	if (zp_core_is_zombie(id))
	{
		zp_class_zombie_get_name(zp_class_zombie_get_current(id), name, charsmax(name))

		// ponytail: G-1, G-2 and G-3 are three ZP classes, the trailer shows one banner for all of them
		if (containi(name, "G-Virus Monster") != -1)
			copy(name, charsmax(name), "G-virus Monster")
	}
	else
		zp_class_human_get_name(zp_class_human_get_current(id), name, charsmax(name))

	set_hudmessage(255, 0, 0, -1.0, 0.05, 0, 0.0, 1.2, 0.0, 0.0)
	ShowSyncHudMsg(id, g_hud_banner, "%s", name)
}
