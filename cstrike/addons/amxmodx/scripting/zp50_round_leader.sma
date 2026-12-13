/*================================================================================

	--------------------------------------------------
	-*- [ZP] Round Leader Draw & G-Monster Mode -*-
	--------------------------------------------------

	Every round: ZP draws a mode as usual (Infection, Nemesis, ... and this
	plugin's G-Monster mode). One random human is drawn as the round's leader,
	who becomes Leon, Claire or Ada. In G-Monster mode one more random human
	is infected into the G-virus Monster class.

	Mode chances are guesses. Ada's stats are guesses too, see TODO.md.

================================================================================*/

#include <amxmodx>
#include <hamsandwich>
#include <zp50_core>
#include <zp50_gamemodes>
#include <zp50_class_human>
#include <zp50_class_zombie>

#define GMONSTER_MODE_NAME "G-Monster"

new g_GameModeGMonsterID
new g_zclass_gvirus
new g_leader_classes[3] // Leon, Claire, Ada
new g_leader                 // this round's leader
new cvar_gmonster_chance, cvar_gmonster_min_players

public plugin_precache()
{
	g_GameModeGMonsterID = zp_gamemodes_register(GMONSTER_MODE_NAME)
}

public plugin_init()
{
	register_plugin("[ZP] Round Leader & G-Monster Mode", "1.0", "TIG")

	cvar_gmonster_chance = register_cvar("zp_gmonster_chance", "20") // guess: 1 in X
	cvar_gmonster_min_players = register_cvar("zp_gmonster_min_players", "0")
}

// Classes are registered in plugin_precache of the class plugins, so look them up here
public plugin_cfg()
{
	g_zclass_gvirus = zp_class_zombie_get_id("G-Virus Monster")
	g_leader_classes[0] = zp_class_human_get_id("RPD Leon Kennedy")
	g_leader_classes[1] = zp_class_human_get_id("Claire Redfield")
	g_leader_classes[2] = zp_class_human_get_id("Ada Wong")
}

// Random alive human, skipping one player (0 skips nobody). Returns 0 if none.
pick_random_human(exclude)
{
	new players[32], num, candidates[32], count

	get_players(players, num, "a")
	for (new i = 0; i < num; i++)
	{
		if (players[i] != exclude && !zp_core_is_zombie(players[i]))
			candidates[count++] = players[i]
	}

	if (!count)
		return 0

	return candidates[random(count)]
}

public zp_fw_gamemodes_choose_pre(game_mode_id, skipchecks)
{
	if (game_mode_id != g_GameModeGMonsterID)
		return PLUGIN_CONTINUE

	if (!skipchecks)
	{
		if (random_num(1, get_pcvar_num(cvar_gmonster_chance)) != 1)
			return PLUGIN_HANDLED

		if (zp_core_get_human_count() + zp_core_get_zombie_count() < get_pcvar_num(cvar_gmonster_min_players))
			return PLUGIN_HANDLED
	}

	return PLUGIN_CONTINUE
}

public zp_fw_gamemodes_choose_post(game_mode_id, target_player)
{
	// One leader every round, whatever the mode
	g_leader = pick_random_human(0)
	if (!g_leader)
		return

	zp_class_human_set_next(g_leader, g_leader_classes[random(sizeof g_leader_classes)])

	// ponytail: respawn applies the new class now instead of at the next spawn. Ham_CS_RoundRespawn is not verified against your AMXX build.
	ExecuteHamB(Ham_CS_RoundRespawn, g_leader)
}

public zp_fw_gamemodes_start(game_mode_id)
{
	if (game_mode_id != g_GameModeGMonsterID)
		return

	// Infect one human who is not the leader into the G-virus Monster class
	new id = pick_random_human(g_leader)
	if (!id)
		return

	zp_class_zombie_set_next(id, g_zclass_gvirus)
	zp_core_infect(id)
}
