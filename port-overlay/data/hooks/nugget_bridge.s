#include "constants/global.h"
#include "constants/flags.h"
#include "constants/vars.h"
#include "constants/items.h"
#include "constants/opponents.h"
#include "constants/songs.h"
	.include "asm/macros.inc"
	.include "asm/macros/event.inc"
	.set FALSE, 0
	.set TRUE, 1
	.section .rodata
	.align 2

@ ゴールデンボールブリッジの ロケットだん（24ばんどうろ）
@ もとの ロムは、負けると きんのたまを 何度でも もらえた。
@ v1.12.3（リーフグリーンは v1.11.1）までは、戦う前に「おわった」に していたので、負けると もう 戦えなかった。
@ きんのたまを もらった ことを FLAG_JP_GOT_BRIDGE_NUGGET に おぼえて、1回だけに する。負けたら ほかの トレーナーと 同じで また 戦える。
@ 番地は 日本版 後期版。NB は 24ばんどうろの 台本の「きんのたまを わたす」ところ。
	.set NB, 0x08178EDE
	.set NB_JOIN, NB + 28            @ 「ところで… ここだけの はなし」から うしろ（もとの まま）
	.set NB_TALK, NB - 0x8C          @ 話しかけた とき：「おみごとーッ！」
	.set NB_TRIG, NB - 0x1F          @ 前を とおった とき：「おみごとーッ！」
	.set NB_POST, NB - 0x63          @ 勝った あとの ことば
	.set TXT_PRIZE, NB + 0x8C
	.set TXT_GOT, NB + 0xB7
	.set TXT_POST, NB + 0x178

EventScript_JpNuggetTalk::
	goto_if_set FLAG_JP_GOT_BRIDGE_NUGGET, NB_TALK + 24
	msgbox TXT_PRIZE
	goto NB_TALK + 8

EventScript_JpNuggetTrigger::
	goto_if_set FLAG_JP_GOT_BRIDGE_NUGGET, NB_TRIG + 24
	msgbox TXT_PRIZE
	goto NB_TRIG + 8

EventScript_JpNuggetGive::
	goto_if_set FLAG_JP_GOT_BRIDGE_NUGGET, NB_JOIN
	giveitem_msg TXT_GOT, ITEM_NUGGET
	setflag FLAG_JP_GOT_BRIDGE_NUGGET
	goto NB_JOIN

@ 前の 版で 負けて「おわった」に なっている セーブデータ：まだ たおしていなければ、話しかけると 戦える
EventScript_JpNuggetPost::
	goto_if_defeated TRAINER_TEAM_ROCKET_GRUNT_6, EventScript_JpNuggetPostWon
	setflag FLAG_JP_GOT_BRIDGE_NUGGET
	call NB
	release
	end
EventScript_JpNuggetPostWon::
	msgbox TXT_POST
	release
	end
