# AltairZ80 + CP/M 2.2 パッケージ（darkstar / Raspberry Pi / macOS）

Peter Schorn さんの AltairZ80 シミュレータ（SIMH系）をソースから
ビルドし、同梱の CP/M 2.2 ディスクでブートするパッケージ。
RunCPM と違い、Altair 8800 のハードウェアごとシミュレートして
本物の CP/M BIOS がディスクイメージから起動する。

## 中身

- `setup-altairz80.sh` セットアップスクリプト
- `altairz80source.zip` 公式ソース（https://schorn.ch/altair_2.php 、
  「GitHubにない簡略化とバグ修正を含む」サイト版そのもの）
- `disks/` CP/M 2.2 ディスク一式（公式 Linux パッケージ同梱のもの）
  - `cpm2` SIMH コマンドファイル（ドライブ割り当て）
  - `cpm2.dsk` A: CP/M 2.2 システム＋ツール（MBASIC等）
  - `app.dsk` B: アプリケーション（Pascal、Prolog等）
  - `i.dsk` I: 8MB ハードディスクイメージ
  - `appleiicpm.dsk` J: Apple II CP/M 形式のデモ

## 使い方

```sh
# Raspberry Pi / Debian 系のみ（Slackware darkstar は不要）
sudo apt update && sudo apt install -y build-essential unzip

unzip altairz80-pi.zip
sh altairz80-pi/setup-altairz80.sh
~/altairz80/run-cpm.sh
```

`A>` プロンプトが出れば CP/M 2.2 が起動している。
`DIR`、`B:`、`STAT` など通常の CP/M コマンドが使える。
終了は CP/M で `HALT` と打って SIMH の `sim>` に落ち、そこで `QUIT`。

## ビルドについて

公式 `makefile_linux` は libpcre と readline の開発ヘッダを要求する。
どちらも任意機能なので、セットアップスクリプトはその define と
リンク指定を外した `makefile_local` を生成してビルドする。
追加パッケージなしで通る。macOS では `-lrt` も外す。
iPhone の iSH のようにメモリの少ない環境では、全ソース一括の
`-O3` コンパイルで落ちることがある。その場合は
`OPT=-O0 sh setup-altairz80.sh` でビルドする。

## 検証状況

- x86_64 Linux（GCC 13）: スクリプトを空の宛先で実行し、
  ビルド成功＋CP/M 2.2 ブート（`A>`）まで確認（2026-12-12）
- 主要ソースは `-std=gnu2x`（C23）でも構文チェックを通るので、
  GCC 15 既定の C23 でも Xhomer のような問題は起きない見込み
- darkstar（Slackware AArch64、GCC 15.2）: 2026-12-12 Yan が実機確認。
  C23 既定のまま警告なくビルド成功、CP/M 2.2 ブート＋`DIR` まで動作
- Raspberry Pi 実機は未検証

## ディスクのリセット

ディスクイメージは書き込み可能な作業コピー。
`~/altairz80/disks/*.dsk` を消してセットアップを再実行すると
初期状態に戻る。

## ライセンス

setup スクリプトとドキュメントは MIT ライセンスです（`LICENSE` 参照）。
AltairZ80 のソースは Peter Schorn さんの MIT 形式ライセンス
（各ファイル冒頭に記載）で再配布できます。ディスクイメージは
対象外です。`NOTICE` を参照してください。
