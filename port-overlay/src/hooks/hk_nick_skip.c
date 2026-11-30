#include "global.h"
#include "event_data.h"

// せってい「ニックネーム」を「しない」に すると、つかまえた あとに ニックネームを きかない（FLAG 0x4AD が たっている とき）。
// たたかいの スクリプトから みられる ように、trysetcaughtmondexflags の ときに フラグを gJpNickSkip に うつす。
#define FLAG_JP_NO_NICKNAME 0x4AD

__attribute__((section("ewram_late"))) u8 gJpNickSkip;

typedef void (*BattleCmdFunc)(void);
#define Cmd_trysetcaughtmondexflags_Orig ((BattleCmdFunc)(0x0802D0A0 | 1))

void JpCmd_trysetcaughtmondexflags(void)
{
    gJpNickSkip = FlagGet(FLAG_JP_NO_NICKNAME) ? 1 : 0;
    Cmd_trysetcaughtmondexflags_Orig();
}
