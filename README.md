# リーフグリーン改良パッチ（日本版リーフグリーン用）のソース

## 次の リリース：v1.11.2（準備ずみ・まだ 公開していない）
「リリース」と 言われたら、このリポジトリの 最新を 取り込んで、次の 1行を 動かす。IPS の zip と、版・CRC・更新履歴を 新しくした HTML が /home/claude/out/release/ に できる。

```
bash tools/release.sh 今のブログ用HTML
```

作業用の 環境が 残っていなければ、先に `bash tools/env_setup.sh ROMの置き場所`。更新履歴の 文は `docs/next_release.txt`、CRC は `docs/crc.txt`。リリースが 終わったら、この節を 消す。

「ポケットモンスター リーフグリーン 改良パッチ」のソース一式です。ファイアレッド改良パッチ（yyoossk/FireRed-Gunk-JP）と同じ機能・同じ修正を、日本版リーフグリーンに入れています。
Pokémon Gunk's FireRed（OnionGunk）と FireRed & LeafGreen+（Deokishisu）の機能を元にしています。

日本版のデコンプは無いため、日本版リーフグリーン後期版（Rev1）のROMに直接手を入れる方式です。ROMのデータそのものは含んでいません。

## ファイアレッド版とちがう所
- 対応表は US リーフグリーン（pret `leafgreen_rev1`）→ 日本版リーフグリーン（symbols/amap.pkl, fmatch.pkl）。
- 直書きのアドレスは tools/xlat.py（日本版ファイアレッド→日本版リーフグリーンの対応）と tools/conv.py で置きかえ、ROMの中身を読んで確かめた。
- cc.sh / asm.sh は -DLEAFGREEN。
- 151匹揃う版：ファイアレッドの野生の表を半分の確率で使う（[LG 132][FR 132]）。ゲームコーナーにストライク（5500枚）を足す。
- Bダッシュ（B を押している間だけ走る）。ランニングシューズはおかあさんから。メニューから パソコン。「これまでの あらすじ」を出さない。

## 組み立て方
コマンド1回で、作業用の環境づくりから 通常版・151匹揃う版の 組み立てまで できる：

```
bash tools/env_setup.sh ROMの置き場所
```

- ROMの置き場所：「Pocket Monsters - LeafGreen (Japan).gba」と「Pocket Monsters - LeafGreen (Japan) (Rev 1).gba」（zip でもよい）が ある フォルダ。ROM は リポジトリに 入れない。
- 入れるもの：コンパイラなど（apt）、pret/pokefirered（ce6406d8）と agbcc（da598c1d）、テスト用の mGBA（83ff0991）と gbarun（emu/gbarun.c）。
- Gunk・FRLG+ から 作った 絵（連れ歩き・ふきだし・バトルハウスの地下の タイル）は `assets/` に できあがった ものを 入れてある（毎回 同じ ROM に なる）。Gunk・FRLG+ は、使う関数の ソースと 表を 読むために 決まった版を 取ってくる。
- できあがり：/home/claude/work/port.gba（通常版）と port151.gba（151匹揃う版）。CRC は `docs/crc.txt` の 最新の 版と 同じに なる。
- そのあとの 組み立て直し：`tools/mk.sh`（通常版）、`tools/mk151.sh`（151匹揃う版）。
- IPS：`python3 -P tools/mkips.py work/port.gba out.ips 初期版.gba 後期版.gba`（どちらに当てても同じROM）。

151匹の入手方法：docs/151_table.md（tools/check151.py で作成、もれなし）。
