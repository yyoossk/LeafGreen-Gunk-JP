#!/bin/bash
# ほかのリポジトリ（Gunk・FRLG+）から作った絵を、リポジトリの assets/ から /home/claude/port に用意する
# （assets/ は 組み立てた結果を そのまま 入れてあるので、Gunk・FRLG+ を 組み立てなくても 毎回 同じ ROM になる）
set -e
R=$(cd "$(dirname "$0")/.." && pwd)
P=/home/claude/port
mkdir -p $P/graphics/gunk_followers $P/data/hooks/room2ts
cp -r $R/assets/gunk_followers/. $P/graphics/gunk_followers/
# 連れ歩きの絵が 64x64 の 7ひき（ハガネール・ルギア・ホウオウ・ホエルオー・カイオーガ・グラードン・レックウザ）は
# assets/ に 64x64 の ならび（gbagfx -mwidth 8 -mheight 8）で 変換した ものが 入っている
cp $R/assets/emoticons_gunk.4bpp $P/graphics/misc/emoticons_gunk.4bpp
cp $R/assets/room2ts/* $P/data/hooks/room2ts/
python3 /home/claude/tools/gen_master.py
