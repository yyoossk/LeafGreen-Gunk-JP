# kit 25：せってい 2ページ・ニックネーム（する／しない）・かせきの すぐ ふっかつ（リーフグリーン）
# python3 -I nk_lg.py ROM STATE TAG opt|skip|ask|full|fossil1|fossil2|fossil3
import sys, struct; sys.path.insert(0, '/home/claude/tools')
from walker import *
from walker import mapid
rom, st, tag, mode = sys.argv[1:5]
OUT = '/tmp/n25/'
g = Game('jp', st, rom=rom); g.run(10)
g.setflag(0x829); g.setvar(0x4020, 250)
P = g.R['party']
def shot(n): g.shot(f'{OUT}{tag}_{mode}_{n}.png')
def downs(n, key='D'):
    for i in range(n): g.cmd(f'tap {key} 1'); g.run(6)
def runscript(data):
    buf = g.R['strbuf'] + 0x200
    for i, b in enumerate(data): g.cmd(f'poke {buf+i:08X} {b:02X}')
    for a, v in ((0x03000EB1, b'\x01'), (0x03000EB0, b'\x00'), (0x03000EB8, struct.pack('<I', buf)), (0x03000EA8, b'\x00')):
        for i, b in enumerate(v): g.cmd(f'poke {a+i:08X} {b:02X}')
def givemon(sp, lv=5): return bytes([0x79]) + struct.pack('<HBHIIB', sp, lv, 0, 0, 0, 0)
def giveitem(it, n): return bytes([0x44]) + struct.pack('<HH', it, n)

if mode == 'opt':
    # スタートメニュー（バッジ なし）：… 7 せってい
    g.tap('S'); g.run(40); downs(7); g.tap('A'); g.run(90); shot('p1')
    for i in range(7): g.cmd('tap D 1'); g.run(8)
    shot('p2top')                                   # 1ページめの いちばん下 → 2ページめの いちばん上
    downs(2); g.cmd('tap R 1'); g.run(10); shot('p2nick')   # ニックネーム → しない
    g.cmd('tap D 1'); g.run(8); shot('wrap')        # 2ページめの 下 → 1ページめの 上
    g.tap('r'); g.run(20); shot('R')                # R で 2ページめ
    g.tap('l'); g.run(20); shot('L')                # L で 1ページめ
    g.tap('B'); g.run(120); print(tag, mode, 'flag_4AD', g.getflag(0x4AD))
elif mode in ('skip', 'ask', 'full'):
    if mode != 'ask': g.setflag(0x4AD)
    data = giveitem(1, 5)                            # マスターボール 5
    if mode == 'full': data += b''.join(givemon(16) for k in range(5))
    runscript(data + b'\x02'); g.run(120)
    print(tag, mode, 'party', g.u8(g.R['cnt']))
    runscript(bytes([0xB6]) + struct.pack('<HBH', 19, 3, 0) + bytes([0xB7, 0x02]))
    for i in range(300):
        if g.in_battle() and g.u32(g.R['bcf']) == g.R['act']: break
        g.tap('B'); g.run(10)
    g.run(20); g.cmd('tap R 1'); g.run(8); g.tap('A'); g.run(90)     # バッグ
    for i in range(4): g.cmd('tap R 1'); g.run(30)
    shot('bag'); g.tap('A'); g.run(30); g.tap('A'); g.run(60)
    for i in range(40):
        g.run(30); shot(f'c{i:02d}')
        if not g.in_battle(): break
        if 12 < i < 22: g.tap('A')
        if i >= 22 and i % 4 == 0: g.tap('A')
    print(tag, mode, 'party_after', g.u8(g.R['cnt']), 'in_battle', g.in_battle())
elif mode.startswith('fossil'):
    which = int(mode[-1]); item = {1: 357, 2: 358, 3: 0x162}[which]   # かいのカセキ・こうらのカセキ・ひみつのコハク
    runscript(giveitem(item, 1) + b'\x02'); g.run(120)
    g.setflag({1: 0x273, 2: 0x272, 3: 0x25E}[which])   # かせきを もらった フラグ（けんきゅうじょは フラグで みる）
    n0 = g.u8(g.R['cnt'])
    g.teleport('CINNABAR_ISLAND_POKEMON_LAB_EXPERIMENT_ROOM', 12, 4); g.run(200); g.face('U'); g.run(10)
    g.tap('A')
    for i in range(24):
        g.run(40); shot(f'{i:02d}')
        g.tap('A')
        if g.idle() and i > 6: break
    print(tag, mode, 'party', n0, '->', g.u8(g.R['cnt']), 'idle', g.idle())
g.close()
