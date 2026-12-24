#!/bin/bash
# 生成物（ROM・ほかのリポジトリから作るファイル）を /home/claude/port に用意する
set -e
P=/home/claude/port
cp -r /home/claude/gunk/graphics/gunk_followers $P/graphics/
# 連れ歩きの絵が 64x64 の 7ひきは 64x64 の ならび（-mwidth 8 -mheight 8）で 変換しなおす（Gunk は 全部 32x32 の ならび）
for n in groudon ho_oh kyogre lugia rayquaza steelix wailord; do
  /home/claude/pret/tools/gbagfx/gbagfx $P/graphics/gunk_followers/$n/overworld.png $P/graphics/gunk_followers/$n/overworld.4bpp -mwidth 8 -mheight 8
done
cp /home/claude/gunk/graphics/misc/emoticons.4bpp $P/graphics/misc/emoticons_gunk.4bpp
F=/home/claude/frlgplus/data/tilesets/secondary/pokemon_center
cp $F/tiles.4bpp.lz $P/data/hooks/room2ts/
for i in $(seq 0 15); do cp $F/palettes/$(printf %02d $i).gbapal $P/data/hooks/room2ts/; done
python3 /home/claude/tools/gen_master.py
