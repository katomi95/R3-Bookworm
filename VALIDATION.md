# v3.1 動作確認

2026年12月26日。配布物は `R3-Bookworm-v3.1-i386.iso`、386,924,544バイトです。以下の画面はすべてこの版の仮想マシンで取得しました。

## 起動と操作

[試験用スクリプト](src/tests/vm.py)でQEMU TCG、SeaBIOS、1コア、1024 MiB、IDE 8 GiB、仮想USB、標準VGA、仮想e1000を使用。Pentium IIIモデルをfamily 6 model 13にし、SSE2とCLFLUSHを追加。PAE、PSE36、SSE3、SSSE3、SSE4.1、SSE4.2、AVX、NX、64bitを無効にしています。ホストCPUのパススルーは使用しません。

|試験|結果|
|---|---|
|BIOSとLive|[起動メニュー](docs/assets/boot.png)から標準のLiveを選び、[Xorg・JWM・xtermと日本語の案内](docs/assets/live.png)を確認しました。|
|ローカルの日本語|Alt＋Nからnanoを起動し、[Mozcで候補を表示](docs/assets/ime.png)。日本語を確定してファイルに保存し、端末で読み戻しました。|
|SSH|QEMU guestfwdの先の[試験用SSH](src/tests/peer.py)で、UTF-8の `e697a5e69cace8aa9e` を受信し、[日本語を返して表示](docs/assets/sshtest.png)しました。外部サーバーでの試験は含みません。|
|有線・無線のメニュー|[仮想有線でDHCP](docs/assets/network.png)。対象無線カードがない場合、5で変更せず停止しました。|
|SSD導入|[ディスク一覧](docs/assets/disks.png)を確認。2で[起動USBを選ぶと停止](docs/assets/reject.png)。1で空の仮想IDEへ書き込み、[GRUBの導入完了](docs/assets/installed.png)を確認。USBを外して再起動し、設定したパスワードでログインしました。|
|メモリ|`free -m` のusedは[Liveで223 MiB](docs/assets/memory.png)、[SSDで213 MiB](docs/assets/ssdmem.png)。いずれも端末起動後の一時点で、ピーク値ではありません。SSDで失敗ユニット0件。|

## 配布物の検査

- xorrisoでEl Torito BIOSとハイブリッドMBRを確認。Windowsへ保存後のISOを再展開し、カーネル、initramfs、SquashFSを内部のSHA256SUMSと照合しました。
- インストール済みパッケージ一覧、カーネル、initramfsは公開版の元にした版と一致。独自コマンドの一致とシェル構文、全413パッケージのcopyright、起動用ライセンス、任意の無線用debや機器別Wi-Fi設定が残っていないことを確認しました。
- 展開した検証専用コピーで `apt-helper` によるDebian公式debの取得とSHA-256照合、ローカルファイルを一般ユーザー権限で読み込む経路を個別に試しました。検証用に名前解決を設定しています。利用条件への同意やファームウェア導入は行っていません。
- 3冊の対応ソースは[検証方法](LICENSING.md)に従って照合しました。

## 実機での確認が必要な項目

過去の構成ではCF-R3のIntel PRO/Wireless 2915ABGでWEXTを指定して接続した実績があります。v3.1はipw2200向けのWEXT自動選択を維持します。公開版での無線接続、実際のファームウェア導入、実機のBIOS・画面・SSD・スリープ・復帰、起動時間は保証していません。既存パーティションの消去からの再導入、代替起動モードもこの版では未再試験です。
