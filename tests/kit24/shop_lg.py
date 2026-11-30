# kit 24：ショップの「もってる かず」と ねだんの「円」（リーフグリーン）
# python3 -I shop_lg.py ROM STATE TAG
# セキエイこうげんの ショップ。いちらんを とる → 1ばんめ（もっていない）と 2ばんめ（スーパーボールを 5こ もらって おく）を えらんで 1こ かう → もういちど えらぶ
import sys, struct; sys.path.insert(0, '/home/claude/tools')
from walker import *
rom, st, tag = sys.argv[1:4]
OUT = '/tmp/s24/'
g = Game('jp', st, rom=rom); g.run(10)
buf = g.R['strbuf'] + 0x200
data = bytes([0x44]) + struct.pack('<HH', 3, 5) + b'\x02'     # giveitem スーパーボール 5
for i, b in enumerate(data): g.cmd(f'poke {buf+i:08X} {b:02X}')
for a, v in ((0x03000EB1, b'\x01'), (0x03000EB0, b'\x00'), (0x03000EB8, struct.pack('<I', buf)), (0x03000EA8, b'\x00')):
    for i, b in enumerate(v): g.cmd(f'poke {a+i:08X} {b:02X}')
g.run(60)
def shot(n): g.shot(f'{OUT}{tag}_{n}.png')
g.teleport('INDIGO_PLATEAU_POKEMON_CENTER_1F', 2, 7); g.run(80); g.face('L'); g.run(20)
g.tap('A'); g.run(60); g.tap('A'); g.run(80); shot('list')
def pick(n):                                   # えらんで「もってる かず」を とる → B で いちらんへ
    g.tap('A'); g.run(40); shot(n); g.tap('B'); g.run(40)
pick('hyper0')                                 # ハイパーボール：もっていない → 0コ
g.cmd('tap D 1'); g.run(8); pick('super5')     # スーパーボール：5コ
g.cmd('tap U 1'); g.run(8)
g.tap('A'); g.run(40); g.tap('A'); g.run(50)   # ハイパーボール ×1
shot('confirm'); g.tap('A'); g.run(60)         # はい
for i in range(4):                             # 「まいど」などは B で すすめる（A だと もう 1こ かって しまう）
    g.tap('B'); g.run(40)
shot('bought'); g.tap('A'); g.run(80); pick('hyper1')   # 「かいに きた」→ かった あと：1コ
g.close()
