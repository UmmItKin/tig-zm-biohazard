/*================================================================================

	-------------------------------------
	-*- [ZP] Server Tips (chat) -*-
	-------------------------------------

	Rotating chat tips from the reference trailer: the SP rule and the /vip
	notice. The trailer shows more system and shop lines, see TODO.md.

================================================================================*/

#include <amxmodx>

#define TIP_INTERVAL 60.0

// The first line is the trailer's SP rule. The second is a best reading of the
// trailer's /vip notice, so check the wording on your server.
new const g_tips[][] = {
	"[系統提示] 造成 300 點傷害能獲得 1 SP (VIP 只需造成 280 點傷害)",
	"[公告] 唔想成日等入 Server？請打 /vip 查看詳情吧！"
}

new g_tip_index

public plugin_init()
{
	register_plugin("[ZP] Server Tips", "1.0", "TIG")

	set_task(TIP_INTERVAL, "show_tip", 0, "", 0, "b")
}

public show_tip()
{
	client_print(0, print_chat, "%s", g_tips[g_tip_index])
	g_tip_index = (g_tip_index + 1) % sizeof g_tips
}
