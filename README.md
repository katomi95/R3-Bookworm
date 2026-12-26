# R3 Bookworm

**Let’s note CF-R3で日本語を書き、SSHで別のマシンを使うための小さなLinux環境です。** Debian 12 i386 ベースの非公式Live ISOです。

[紹介サイト](https://katomi95.github.io/R3-Bookworm/) · [使い方](GUIDE.md) · [v3.1 リリース](https://github.com/katomi95/R3-Bookworm/releases/tag/v3.1) · [動作確認](VALIDATION.md) · [ビルド](BUILD.md) · [ライセンス](LICENSING.md)

**開発記（note）**　[ベッドから一歩も動きたくなかったので、Linuxディストリビューションを作った](https://note.com/katomi95/n/n3f15d04bded8)

[![R3 Bookwormの日本語端末。仮想マシンでの起動画面](docs/assets/live.png)](https://katomi95.github.io/R3-Bookworm/)

## 最初の起動

1. [ISO（369 MiB）](https://github.com/katomi95/R3-Bookworm/releases/download/v3.1/R3-Bookworm-v3.1-i386.iso) と [SHA-256](https://github.com/katomi95/R3-Bookworm/releases/download/v3.1/R3-Bookworm-v3.1-i386.iso.sha256) を入手し、検査値を照合してください。GitHubの「Code → Download ZIP」は構築用ソースです。
2. [ガイド](GUIDE.md)に沿ってUSBメモリにDDモードで書き込み、レガシーBIOSで起動します。USBメモリは上書きされます。起動メニューの1でLive環境を試せます。
3. Alt＋Nで今日のメモ、Ctrl＋SpaceでMozc、Alt＋SでSSH。`r3-help` でヘルプ、`sudo r3-net` でネットワークを設定します。

**Liveで作ったデータや設定は電源を切ると消えます。** SSDへのインストールは手動です。`sudo r3-install` の1と2は最終確認後に対象ディスク全体を使います。OSやデータを残したいディスクには使わないでください。3は情報表示のみです。

```text
f845a32aaa53efe1544ed1cc435767d0230ec3618d834dbc213d35b249378be4  R3-Bookworm-v3.1-i386.iso
```

## 構成と制約

|項目|v3.1|
|---|---|
|対象|Pentium M世代の32bit x86、非PAE、レガシーBIOS。UEFI専用機は対象外|
|システム|Debian 12 i386、Linux 6.1.0-59-686、Xorg、JWM、xterm|
|入力・編集|Fcitx5＋Mozc、代替のuim＋Anthy、IPAゴシック、nano|
|通信|OpenSSHクライアント、有線DHCP・固定IPv4、WPA2-PSK / AES、ipw2200用WEXT自動選択|
|試験例|QEMU 1コア、1024 MiB。起動後の使用例はLive 223 MiB、SSD 213 MiB。実機の性能や周辺機器の動作は保証しません。|

**無線LAN**　Intel 2200・2915用のファームウェアは別途取得します。有線LANで `sudo r3-net` の5を選び、使用条件を確認してから3で接続します。別のPCでDebianのパッケージを入手する手順も [ガイド](GUIDE.md) にあります。動作中の旧版を入れ直す必要はありません。

## 開発・再配布

- [独自コードと試験スクリプト](src/) · [更新内容](CHANGELOG.md) · [パッケージ対応表](distribution/packages.tsv) · [ソース対応表](distribution/sources.tsv)
- 独自のコード・設定・文書は [MIT](LICENSE)。ISO内の各パッケージにはそれぞれのライセンスが適用されます。[同じリリース](https://github.com/katomi95/R3-Bookworm/releases/tag/v3.1)で第三者の対応ソース全3冊とオフラインガイドを配布しています。[再配布の確認記録](LICENSING.md)をご覧ください。
- Debian Project およびPCメーカーによる公式配布ではありません。
