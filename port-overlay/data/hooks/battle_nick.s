@ つかまえた あとの「ニックネームを つけますか？」を せっていで とばす
@ BattleScript_CaughtPokemonSkipNewDex（リーフグリーン Rev1 0x081BD5B7）の あたまを goto で ここへ
	.section .rodata
	.align 2
	.set STRINGID_GIVENICKNAMECAPTURED, 269
	.set gBattleCommunication, 0x02023DE2
	.set gPlayerPartyCount, 0x02023F89
	.set JpBS_TryGiveCaughtMonNick, 0x081BD5C1     @ trygivecaughtmonnick（もとの ばしょ）
	.set JpBS_GiveCaughtMonToPC, 0x081BD5C6        @ givecaughtmon ＋「ボックスに おくられた」
	.set JpBS_CaughtPokemonSkipNickname, 0x081BD5D4

	.global BattleScript_JpCaughtNick
BattleScript_JpCaughtNick:
	.byte 0x29, 1                                  @ jumpifbyte CMP_NOT_EQUAL, gJpNickSkip, 1, BattleScript_JpAskNick
	.4byte gJpNickSkip
	.byte 1
	.4byte BattleScript_JpAskNick
	.byte 0x29, 0                                  @ jumpifbyte CMP_EQUAL, gPlayerPartyCount, 6, givecaughtmon（ボックスへ）
	.4byte gPlayerPartyCount
	.byte 6
	.4byte JpBS_GiveCaughtMonToPC
	.byte 0x28                                     @ goto SkipNickname
	.4byte JpBS_CaughtPokemonSkipNickname
BattleScript_JpAskNick:
	.byte 0x10                                     @ printstring STRINGID_GIVENICKNAMECAPTURED
	.2byte STRINGID_GIVENICKNAMECAPTURED
	.byte 0x3a                                     @ waitstate
	.byte 0x2e                                     @ setbyte gBattleCommunication, 0
	.4byte gBattleCommunication
	.byte 0
	.byte 0x28                                     @ goto trygivecaughtmonnick
	.4byte JpBS_TryGiveCaughtMonNick
