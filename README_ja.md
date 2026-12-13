# Raspberry Pi で P/OS（Xhomer、DEC Professional 350 エミュレータ）

2026-12-11 作成。CP/M の RunCPM パッケージの姉妹編。

## 中身

- `setup-xhomer-pi.sh` セットアップスクリプト。Xhomer 本体は
  Yan の Fork https://github.com/akirayan/Xhomer から clone する
  （CeRiAl/Xhomer の Fork。現代 GCC 対策2件をコミット済み:
  -fno-common 既定でのリンク修正と、GCC 15 の C23 既定対策として
  Makefile で `-std=gnu17` に固定。2026-12-12 にパッチ同梱方式から移行）
- `pos32.rd.gz` P/OS 3.2 ハードディスクイメージ（公式 xhomer.isani.org 配布、
  md5 a611327714417d9b629cd20e540ce974、展開 67,108,864 バイト）
- `venix2.rd.gz` Venix 2.0 ハードディスクイメージ（同公式、
  md5 22d5c154c11cc762f03d609ddbce4d0b、展開 33,554,432 バイト）

## Raspberry Pi でのセットアップ

```sh
sudo apt update
sudo apt install -y git build-essential libsdl2-dev libncurses-dev libx11-dev
sh setup-xhomer-pi.sh
~/xhomer-pro/run-pos.sh
```

setup スクリプトは、インストールされているライブラリに応じて
SDL2（X 不要。macOS では brew install sdl2、XQuartz 不要）、
curses（テキスト端末、通常の ssh で可）、X11 の各ドライバを
ビルドします。run スクリプトの既定は curses（ssh でも可）→ SDL2 →
X11 の順です。ただし P/OS はグラフィックス／メニュー系なので、
run-pos.sh の既定は SDL2（ある場合）です。引数で切り替えられます: ./run-pos.sh curses

注意: curses ドライバは、ビットマップ画面を字形照合でテキストに
戻して表示します。テキスト画面（P/OS、RT-11、Venix）は ssh でも
読めますが、Venix の demo アカウントのようなビットマップ
グラフィックスは表現できず、密度ブロック表示になります。
グラフィックスには SDL2 か X11 を使ってください。

- P/OS 3.2: `~/xhomer-pro/run-pos.sh`、ログイン画面で Return か DO
- Venix 2.0: `~/xhomer-pro/run-venix.sh`、login: root または demo、パスワードなし
  （Y2K バグ回避のため force_year = 99 を設定済み）
- 終了: エミュレータのウィンドウにフォーカスして Ctrl-F1 → Shutdown emulator

ディスクイメージは書き込み可能です。壊れたら setup を再実行する前に
`~/xhomer-pro/disks/*.rd` を消せば、元のイメージから展開し直します。

## 検証済み（2026-12-11、x86_64 Linux 上）

- Xhomer（HEAD 01d0c5e、2012 年のコード）にパッチを当て、
  `make USE_CURSES=N USE_SDL=N USE_X=Y` でビルド成功
- P/OS 3.2 が V3.2 ログイン画面まで、Venix 2.0 が login: まで起動
- セットアップスクリプト自体も空のディレクトリに対して実行し、
  ビルドから配置まで通ることを確認

ARM64 実機検証済み: 2026-12-12、Slackware AArch64 -current
（GCC 15.2、darkstar）で gnu17 固定後にビルド成功し、
P/OS と Venix の両方が起動した。Raspberry Pi 実機は未検証だが、
同じ ARM64 Linux なので通る見込み。
macOS では XQuartz が別途必要で、Apple clang の厳しさで
追加の修正が要る可能性があります。

## RT-11 V5.3 (added 2026-12-12)

`run-rt11.sh` boots RT-11 V5.3 from `rt11v53.rd.tgz`
(official Xhomer site, md5 ce604ff437514808f820f93d33639167;
Mentec hobbyist license in `pdp11_license.txt`).
Boot-tested under Xvfb: KMON prompt `.` with `?KMON-W-No date`.
Try `DIR`, `HELP`. RT-11 is single-user: no login, no user areas.

## ライセンス

setup スクリプトとドキュメントは MIT ライセンスです（`LICENSE` 参照）。
ディスクイメージは対象外で、権利は各権利者に帰属します。保存と
個人・非商用利用のため無改変で同梱しています。出所・md5・条件は
`NOTICE` を参照してください。
