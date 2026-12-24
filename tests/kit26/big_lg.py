# kit 26：大きい ポケモン（64x64 の 連れ歩き）の 絵（リーフグリーン）
# python3 -I big_lg.py ROM STATE TAG SPECIES [shiny] [mode]
#   mode walk（ふつう）：手持ちの 先頭を SPECIES に して、トキワシティで 右・上・左・下に 歩き、画面を とる
#   mode door：トキワの ポケモンセンターに はいって でる　mode town：タマムシシティ（人が おおい）を あるく
#   mode swap：大きい → ピカチュウ → 大きい と 先頭を いれかえる（マップを よみなおす）
import sys, struct; sys.path.insert(0, '/home/claude/tools')
from walker import *
import mkmon
rom, st, tag, sp = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
shiny = len(sys.argv) > 5 and sys.argv[5] == '1'
mode = sys.argv[6] if len(sys.argv) > 6 else 'walk'
OUT = '/tmp/b26/'
g = Game('jp', st, rom=rom); g.run(10); g.setvar(0x4020, 250)
P = g.R['party']
def setlead(s):
    d = mkmon.mon(s, level=50, nick='ポケモン', pid=0x2001, moves=(33, 0, 0, 0), shiny=shiny)
    for i, b in enumerate(d): g.cmd(f'poke {P+i:08X} {b:02X}')
def shot(n): g.shot(f'{OUT}{tag}_{n}.png')
setlead(sp)
if mode == 'walk':
    g.teleport('VIRIDIAN_CITY', 20, 22); g.run(200)
    for k, d in enumerate('RULD'):
        g.cmd(f'hold {d} 33'); g.run(30); shot(k)
elif mode == 'door':
    g.teleport('VIRIDIAN_CITY', 26, 28); g.run(200); shot(0)     # ポケモンセンターの まえ
    g.cmd('hold U 40'); g.run(120); shot(1)                        # はいる
    g.cmd('hold D 40'); g.run(150); shot(2)                        # でる
    g.cmd('hold D 34'); g.run(30); shot(3)
elif mode == 'town':
    g.teleport('CELADON_CITY', 30, 15); g.run(200)
    for k, d in enumerate('LLDDRR'):
        g.cmd(f'hold {d} 33'); g.run(20); shot(k)
elif mode == 'swap':
    g.teleport('VIRIDIAN_CITY', 20, 22); g.run(200); g.cmd('hold R 33'); g.run(30); shot(0)
    setlead(25); g.teleport('VIRIDIAN_CITY', 20, 22); g.run(200); g.cmd('hold R 33'); g.run(30); shot(1)
    setlead(sp); g.teleport('VIRIDIAN_CITY', 20, 22); g.run(200); g.cmd('hold R 33'); g.run(30); shot(2)
    g.cmd('hold L 33'); g.run(30); shot(3)
g.close()
