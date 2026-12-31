#!/bin/bash
# 作業用の環境を 1回で 用意する（コンテナが 新しく なったとき用）
#   bash tools/env_setup.sh ROMの置き場所
#   ROMの置き場所：「Pocket Monsters - LeafGreen (Japan).gba」と「… (Rev 1).gba」（zip でもよい）が ある フォルダ
# 中身：
#   1. コンパイラなど（apt）
#   2. pret/pokefirered（決まった コミット）を /home/claude/pret に 置いて leafgreen_rev1 を 組み立て、/home/claude/port を 作る
#   3. agbcc を pret と port に 入れる
#   4. テスト用の エミュレーター（mGBA を 決まった コミットで）と gbarun を 組み立てる
#   5. 道具・シンボル・ROM を 置いて、通常版と 151匹揃う版を 組み立てる
# Gunk・FRLG+ は、使う関数の ソースと マスターの トレーナーの 表を 読むので 決まった版を 取ってくる（絵は assets/ の ものを 使う）。
set -e
R=$(cd "$(dirname "$0")/.." && pwd)
H=/home/claude
ROMSRC=${1:?ROMの置き場所を 指定して ください}
PRET_REV=ce6406d8c          # pret/pokefirered
AGBCC_REV=da598c1d918402c42c0c0d7128ba14567f3175e9
MGBA_REV=83ff09919a1ae7a580868fa2a955e01c3454bd59
J=$(nproc)

echo "== 1. apt"
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
  build-essential git cmake python3 python3-pil unzip \
  binutils-arm-none-eabi gcc-arm-none-eabi libnewlib-arm-none-eabi \
  libpng-dev zlib1g-dev liblzma-dev libfreetype-dev libzip-dev >/dev/null

echo "== 2. pret"
[ -d $H/pret ] || git clone -q https://github.com/pret/pokefirered.git $H/pret
git -C $H/pret checkout -q $PRET_REV

echo "== 3. agbcc"
[ -d $H/agbcc_src ] || git clone -q https://github.com/pret/agbcc.git $H/agbcc_src
git -C $H/agbcc_src checkout -q $AGBCC_REV
(cd $H/agbcc_src && [ -x agbcc ] || ./build.sh >/dev/null && ./install.sh $H/pret >/dev/null)
(cd $H/pret && make -j$J tools >/dev/null && make -j$J leafgreen_rev1 >/dev/null && sha1sum -c leafgreen_rev1.sha1)
arm-none-eabi-nm $H/pret/pokeleafgreen_rev1.elf > /tmp/us.nm
rm -rf $H/port && cp -a $H/pret $H/port
cp -r $R/port-overlay/. $H/port/
mkdir -p $H/port/pb $H/port/pb151

echo "== 3b. Gunk と FRLG+"
[ -d $H/gunk ] || { git clone -q https://github.com/OnionGunk/pokemon-gunks-firered $H/gunk
  git -C $H/gunk checkout -q da541c9fa7d6bd2ce75c8b110db464e6aae5bc6d
  git -C $H/gunk apply $R/gunk-jp.patch
  (cd $H/agbcc_src && ./install.sh $H/gunk >/dev/null)
  # ヘッダーの 自動生成だけ 使う（リンクは とおらなくて よい）
  (cd $H/gunk && make -j$J tools >/dev/null 2>&1 && (make -j$J >/tmp/gunkmake.log 2>&1 || true)); }
[ -d $H/frlgplus ] || { git clone -q https://github.com/Deokishisu/FRLG-Plus $H/frlgplus; git -C $H/frlgplus checkout -q f198fb944256778dd022946ba4be6675b287472f; }

echo "== 4. mGBA と gbarun"
[ -d $H/mgba_src ] || git clone -q https://github.com/mgba-emu/mgba.git $H/mgba_src
git -C $H/mgba_src checkout -q $MGBA_REV
cmake -S $H/mgba_src -B $H/mgba_src/build -DCMAKE_BUILD_TYPE=Release -DBUILD_STATIC=ON -DBUILD_SHARED=OFF \
  -DBUILD_QT=OFF -DBUILD_SDL=OFF -DUSE_EPOXY=OFF -DUSE_FFMPEG=OFF -DUSE_SQLITE3=OFF -DUSE_ELF=OFF \
  -DUSE_DISCORD_RPC=OFF -DUSE_MINIZIP=OFF -DUSE_LIBZIP=OFF -DM_CORE_GB=OFF >/dev/null
make -C $H/mgba_src/build -j$J mgba >/dev/null
mkdir -p $H/emu
D=$(grep -h "C_DEFINES" $H/mgba_src/build/CMakeFiles/mgba.dir/flags.make | sed 's/C_DEFINES = //')
gcc -O2 $D -o $H/emu/gbarun $R/emu/gbarun.c -I$H/mgba_src/include -I$H/mgba_src/src -I$H/mgba_src/build/include \
  $H/mgba_src/build/libmgba.a -lpng -lz -lm -lpthread -llzma -lfreetype 2>/dev/null
printf 'peek 08000000 4\n' | $H/emu/gbarun $H/pret/pokeleafgreen_rev1.gba - | grep -q '^08000000:' && echo "gbarun OK"

echo "== 5. 道具・ROM・組み立て"
ln -sfn $R/tools $H/tools; ln -sfn $R/tools $H/lgtools
mkdir -p $H/work $H/roms $H/out
cp /tmp/us.nm $H/work/us.nm; cp $R/symbols/*.pkl $H/work/
for f in "$ROMSRC"/*; do
  case "$f" in *.zip) unzip -oq "$f" -d $H/roms ;; *.gba) cp "$f" $H/roms/ ;; esac
done
ls "$H/roms/Pocket Monsters - LeafGreen (Japan) (Rev 1).gba" "$H/roms/Pocket Monsters - LeafGreen (Japan).gba" >/dev/null
bash $R/tools/setup_assets.sh >/dev/null
bash $R/tools/mk.sh | tail -1
bash $R/tools/mk151.sh | tail -1
python3 -c "import zlib,sys
for f in sys.argv[1:]: print(f, '%08X' % zlib.crc32(open(f,'rb').read()))" $H/work/port.gba $H/work/port151.gba
echo "== できあがり（CRC は docs/crc.txt の 最新の 版と 同じに なるはず）"
