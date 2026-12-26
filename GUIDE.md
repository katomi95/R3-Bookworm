# R3 Bookworm v3.1　使い方

CF-R3で日本語のメモを書き、SSHで別のマシンを使うための非公式Linuxです。まずは **Live** でキーボード、画面、ネットワークを試してください。SSDへの書き込みは手動インストーラで最終確認をしたときに始まります。

## 1　起動USBを作る

[GitHub Releases](https://github.com/katomi95/R3-Bookworm/releases/tag/v3.1) から `R3-Bookworm-v3.1-i386.iso`（369 MiB）を取得します。WindowsではダウンロードしたフォルダーでPowerShellを開き、下の結果が `True` になることを確認します。

```powershell
(Get-FileHash -Algorithm SHA256 -LiteralPath .\R3-Bookworm-v3.1-i386.iso).Hash -eq 'f845a32aaa53efe1544ed1cc435767d0230ec3618d834dbc213d35b249378be4'
```

1. [Rufus](https://rufus.ie/ja/) で書き込み先のUSBメモリの型番と容量を確認します。**選んだUSBメモリの内容はすべて消えます。**
2. ISOを選択し、選べる場合はMBRとBIOSに設定します。書き込み方式を聞かれたら **DDイメージモード** を選びます。書き込み後のWindowsのフォーマット要求はキャンセルします。
3. CF-R3をシャットダウンし、AC電源とUSBを接続して起動します。PanasonicロゴでEsc、必要に応じてF2で起動順とレガシーUSBの項目を確認します。BIOSやUSB機器によっては起動できません。対応する外付け光学ドライブがあれば、CD-RにISOイメージとして書き込む方法もあります。
4. 起動メニューは **1** が標準です。画面が乱れるときは2（無加速）、3（VESA）の順に試します。4はAnthy、5は診断端末です。

![BIOS用の起動メニュー](docs/assets/boot.png)

## 2　日本語で書く

端末の上部に `LIVE` が表示されます。**Liveで作ったメモ、鍵、ネットワーク設定、後から導入したファームウェアは再起動で失われ、SSDへの導入時にも引き継がれません。**

![Liveの日本語端末](docs/assets/live.png)

|目的|操作|
|---|---|
|今日のメモ|Alt＋N。nanoで `~/Notes/日付.txt` を開きます。|
|日本語入力|Ctrl＋Space または半角・全角。`nihongo` → 空白で変換 → 再度空白で候補 → Enterで確定します。AnthyはShift＋Spaceです。|
|保存と終了|Ctrl＋O、Enterで保存。Ctrl＋Xで終了。保存前の版は `~/.local/share/r3/backups` に残ります。|
|端末を増やす|Alt＋Enter。Alt＋Tabで切り替えます。|
|コピーと貼り付け|xtermで文字列をマウス選択し、Ctrl＋Shift＋C。元の端末を開いたまま別の端末でCtrl＋Shift＋V。接続先がエディタなら入力モードを確認します。|
|情報とヘルプ|`r3-info`、`r3-help`。メニューはAlt＋F1です。|
|電源を切る|保存後にR3メニューの「電源を切る」または `r3-power poweroff`。確認に `y` とEnterを入力します。導入中は電源を切らないでください。|

![nano上のMozc変換候補](docs/assets/ime.png)

## 3　ネットワークとSSH

有線LANはDHCPで自動取得します。`r3-net` でIP・経路・DNSを確認し、変更は本体で `sudo r3-net` を実行します。1で有線DHCP、2で有線IPv4固定、3でWi-Fi登録、4で登録削除、5で対応カードのファームウェアを別途取得します。起動メニューの番号とは別です。

![ネットワーク設定](docs/assets/network.png)

### Intel PRO/Wireless 2200・2915

公開ISOには `firmware-ipw2x00` を含めていません。以下は `ipw2200` 対応カード向けです。ほかのカードは必要なドライバとファームウェアを個別に確認してください。

1. **有線LANが使えるとき** はLANケーブルを接続します。**オフラインのとき** は別のPCで [Debian公式パッケージ](https://packages.debian.org/bookworm/all/firmware-ipw2x00/download) を取得し、`/home/r3/firmware-ipw2x00_20230210-5_all.deb` に置きます。SSD導入後なら別のUSBメモリを使えます。Liveの管理者権限は限定されるため、有線LANが簡単です。
2. `sudo r3-net` で **5** を選びます。検出後、取得・照合の確認に半角 `y` を入力します。既定のファイルがあればそちらを優先し、公式SHA-256と違う場合は中止します。ファイル名や検査値の変更で回避しないでください。
3. 使用条件の表示に進み、内容を確認して同意する場合に限り「はい」を選びます。導入後はドライバが読み直されます。SSDの場合、必要なら再起動します。
4. もう一度 `sudo r3-net` で **3** を選びます。ipw2200の場合のみWEXTが自動選択されます。SSIDとパスフレーズ（半角ASCII 8〜63文字）を入力し、`y` で適用します。WPA2パーソナル、AES/CCMPに対応します。設定は機器ごとに1件です。
5. 20秒ほど待ち `r3-net` でIPv4アドレスと経路を確認します。Liveで導入後にSSDへインストールした場合は、SSDでもう一度設定します。

SSD導入後のオフライン転送例です。FAT32の別のUSBメモリの直下にdebを置きます。`lsblk` の表示で型番・容量・パーティションを照合し、`/dev/sdX1` を実際の**転送用USBのパーティション**に置き換えます。各行が成功したことを確認してから進みます。

```sh
lsblk -o NAME,SIZE,MODEL,TRAN,FSTYPE,MOUNTPOINTS
sudo mkdir -p /mnt/r3fw
sudo mount -o ro,nosuid,nodev,noexec /dev/sdX1 /mnt/r3fw
cp /mnt/r3fw/firmware-ipw2x00_20230210-5_all.deb /home/r3/
sudo umount /mnt/r3fw
sudo r3-net
```

接続できない場合はSSD上で次を確認します。`wlp2s4` は実際の機器名に置き換えます。`wpa_state=COMPLETED` は認証成功です。IPv4、経路、名前解決も別途確認してください。ログを共有する場合はSSID・MACアドレス・ユーザー名等を伏せます。

```sh
sudo /usr/sbin/rfkill list
sudo wpa_cli -i wlp2s4 status
sudo journalctl -b -u wpa_supplicant@wlp2s4 -n 15 --no-pager
r3-net
resolvectl query deb.debian.org
```

### SSHにつなぐ

Alt＋Sで `user@host` とポート番号（既定は22）を入力します。端末で `ssh user@host` も使えます。初回は相手のホスト鍵の指紋を管理者と照合してください。接続先の文字コードはUTF-8を使います。日本語の変換は手元で行います。

SSDでは `~/.ssh/config` に接続先を保存し、`ssh desk` やAlt＋Sで `desk` と入力できます。下の例は実際のホストとユーザー名に置き換えます。パスワードは記載しません。標準以外のポートを使うときは、端末から `ssh desk` で設定を利用できます。

```text
Host desk
    HostName desktop.example.org
    User yourname
```

## 4　SSDに導入する場合だけ

**ディスク全体を使います。既存のOS・ファイル・鍵・復旧領域は保持できません。** バックアップを確認し、バックアップ先や不要な外部ディスクを外します。AC電源と起動USBは接続したままにします。内蔵固定ATA、512バイト論理セクタ、4 GiB以上2 TiB未満が対象です。

1. Live端末で `sudo r3-install` を実行します。まず3で一覧だけを確認します。USBは選択できません。
2. 再実行して空の内蔵ディスクなら1、既存OSを消してよい場合のみ2を選びます。表示された型番と容量を確認し、対象ディスク全体の名前を入力します。
3. 2の場合は表示された `ERASE` を含む確認文字列を入力します。媒体の検査が終わったらSSDの `r3` 用パスワードを2回入力します。半角ASCII 10〜127文字で、空白とコロンは使えません。
4. 最終確認で対象を再確認します。実行するときだけ画面指定の `INSTALL` を含む文字列を入力します。**空欄で中止できます。確定後は取り消せません。** この初期化は再インストール用で、データの安全消去を保証しません。
5. 「導入完了」の後で電源を切り、起動USBを外します。`r3` と設定したパスワードでログインし、端末上部の `SSD` 表示を確認します。

![仮想ディスクの一覧。機器名は環境で異なります](docs/assets/disks.png)

## 5　使い続けるために

SSDで `sudo apt update`、`sudo apt upgrade`、`check-support-status` を実行し、更新とサポート対象を定期的に確認します。APTの既定はmainです。任意の無線ファームウェアも更新対象にする場合は、条件を確認して `/etc/apt/sources.list` の2行で `main` の後に空白と `non-free-firmware` を追加します。

ふたを閉じても自動スリープしない設定です。スリープと復帰は機種と周辺機器に依存します。移動時は保存して電源を切ってください。Debian 12 i386のLTSは[2028年6月30日までの予定](https://www.debian.org/releases/bookworm/)で、パッケージごとに対象範囲が異なります。

対応ソースと使用条件は [配布記録](https://github.com/katomi95/R3-Bookworm/blob/v3.1/LICENSING.md) を参照してください。
