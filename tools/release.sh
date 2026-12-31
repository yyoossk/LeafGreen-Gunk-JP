#!/bin/bash
# 「リリース」と言われたら これを 1回 動かす（リーフグリーン改良パッチ）
#   bash tools/release.sh [今の ブログ用 HTML]
# 前もって：作業用の 環境が なければ bash tools/env_setup.sh ROMの置き場所
# すること：通常版・151匹揃う版を 組み立てる → docs/crc.txt と 同じか 確かめる → IPS を 作り、初期版・後期版の
#   どちらに 当てても 同じ ROM に なるか 確かめる → zip → HTML の 版・CRC・更新履歴を 新しくする
# できあがり：/home/claude/out/release/
set -e
R=$(cd "$(dirname "$0")/.." && pwd); H=/home/claude; N=リーフグリーン改良パッチ
read -r V C1 C2 <<< "$(grep '^v' $R/docs/crc.txt | tail -1)"
R0="$H/roms/Pocket Monsters - LeafGreen (Japan).gba"; R1="$H/roms/Pocket Monsters - LeafGreen (Japan) (Rev 1).gba"
cp -r $R/port-overlay/. $H/port/; [ -L $H/tools ] || cp -r $R/tools/. $H/tools/
bash $H/tools/mk.sh >/tmp/rel1.log 2>&1; bash $H/tools/mk151.sh >/tmp/rel2.log 2>&1
grep -q BUILD_OK /tmp/rel1.log && grep -q BUILD151_OK /tmp/rel2.log || { echo "組み立てに 失敗"; tail -5 /tmp/rel1.log /tmp/rel2.log; exit 1; }
O=$H/out/release; rm -rf $O; D="$O/$N $V"; mkdir -p "$D/通常版" "$D/151匹揃う版"
A="$D/通常版/$N $V.ips"; B="$D/151匹揃う版/$N 151匹揃う版 $V.ips"
python3 -P $H/tools/mkips.py $H/work/port.gba "$A" "$R0" "$R1" >/dev/null & python3 -P $H/tools/mkips.py $H/work/port151.gba "$B" "$R0" "$R1" >/dev/null & wait
python3 -I - "$R0" "$R1" "$A" $C1 "$B" $C2 <<'PY'
import sys,zlib
r0,r1,a,c1,b,c2=sys.argv[1:]
def ap(rom,p):
    x=bytearray(rom); i=5
    while p[i:i+3]!=b'EOF':
        o=int.from_bytes(p[i:i+3],'big'); n=int.from_bytes(p[i+3:i+5],'big'); i+=5
        if n: x[o:o+n]=p[i:i+n]; i+=n
        else: n=int.from_bytes(p[i:i+2],'big'); x[o:o+n]=p[i+2:i+3]*n; i+=3
    return '%08X'%zlib.crc32(bytes(x))
bad=0
for ips,c in((a,c1),(b,c2)):
    for r in(r0,r1):
        g=ap(open(r,'rb').read(),open(ips,'rb').read()); print(ips.split('/')[-1],r.split('/')[-1],g,'OK' if g==c else 'ちがう（docs/crc.txt は %s）'%c); bad|=g!=c
sys.exit(bad)
PY
(cd $O && python3 -I - "$N $V" <<'PY'
import zipfile,os,sys
d=sys.argv[1]
with zipfile.ZipFile(d+'.zip','w',zipfile.ZIP_DEFLATED) as z:
    for r,_,fs in os.walk(d):
        for f in sorted(fs): z.write(os.path.join(r,f))
print([i.filename for i in zipfile.ZipFile(d+'.zip').infolist()])
PY
)
rm -rf "$D"
if [ -n "$1" ]; then python3 -I $R/tools/release_html.py "$1" "$O/ポケットモンスター リーフグリーン 改良パッチ.html"; else echo "HTML：今の ブログ用 HTML の 場所を 引数に つけると 新しくする"; fi
ls -la $O
