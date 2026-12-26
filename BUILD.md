# R3 Bookworm の構築

本体の CF-R3 とは別に、i386 を実行できる Linux amd64 の使い捨てVMを用意します。root、独立したマウント名前空間、Linuxの所有者とパーミッションを保持できる領域、HTTPSが必要です。外部ディスクを接続しないでください。信頼できるコードを確認してから作業します。

## Debianの公開アーカイブから作る

ホストの依存例は `mmdebstrap arch-test debian-archive-keyring apt gpg curl ca-certificates util-linux xorriso isolinux syslinux-common squashfs-tools zstd`。`arch-test i386` で32bitを実行できることを確認します。リポジトリの直下から開始し、空白のないパスで作業してください。

```bash
set -eu
src="$PWD/src"
mkdir out
cd out
sudo unshare --mount --propagation private bash "$src/bootstrap.sh"
sudo unshare --mount --propagation private bash "$src/configure.sh"
sudo unshare --mount --propagation private bash "$src/image.sh"
sha256sum -c R3-Bookworm-v3.1-i386.iso.sha256
```

1. `bootstrap.sh` はDebian 12のアーカイブ鍵2本の指紋を照合し、mainから [指定パッケージ](src/packages) と依存を取得します。
2. `configure.sh` は日本語、ネットワーク、Liveログイン、initramfsとパッケージ一覧を用意します。32bit非PAEのカーネルであることをチェックします。
3. `image.sh` は独自ファイルとライセンスを配置し、SquashFS・ISOLINUX・ハイブリッドMBRを生成します。`SYSLINUX_ROOT` の既定値は `/usr/lib`。隣の `../share/doc/` にも isolinux と syslinux-common のcopyrightが必要です。任意の無線ファームウェアはビルド時に取得しません。

公開版は検証済みの旧版のDebianルートを一時領域に展開し、未導入の別添ファームウェア一式を除外して `image.sh` で再生成しました。カーネル・initramfs・インストール済みパッケージの一覧は旧版と一致します。上記の新規構築に旧版は不要です。取得時点の更新、署名、日時や圧縮処理で結果が変わるため、同じハッシュの再現は保証しません。上記の新規構築経路はこのリリース時に通しで再試験していません。

## 公開版のルートを使って再構成する

v3.1のISOをリリースから取得し、[検査値](README.md)と照合します。変更していないISOのみを使います。新規構築の手順と混ぜず、使い捨てVMで実行します。

```bash
set -eu
src="$PWD/src"
iso="$PWD/R3-Bookworm-v3.1-i386.iso"
echo "f845a32aaa53efe1544ed1cc435767d0230ec3618d834dbc213d35b249378be4  $iso" | sha256sum -c -
mkdir rebuild
cd rebuild
xorriso -osirrox on -indev "$iso" -extract /live "$PWD/live"
(cd live && sha256sum -c SHA256SUMS)
sudo unsquashfs -d rootfs live/filesystem.squashfs
cp live/manifest.tsv .
touch .initramfs-ready
sudo unshare --mount --propagation private bash "$src/image.sh"
```

この方法では `src/packages` や `configure.sh` の変更は反映しません。変更版の配布では必ず別の版とファイル名に変更し、対応するソース・著作権表示も更新します。

## QEMU

`qemu-system-x86`、SeaBIOS、Python 3、Paramiko を用意します。以下はリポジトリ直下から一般ユーザーで実行する例です。空の試験専用ディレクトリを使い、実ディスクや既存のイメージを指定しないでください。8 GiBのスパースファイル `test.raw` を新規作成します。試験用SSHはQEMUのguestfwd内で完結し、外部ポートを開きません。

```bash
mkdir trial
cd trial
python3 ../src/tests/vm.py ../out/R3-Bookworm-v3.1-i386.iso usb 1024
```

別の端末で同じ `trial` に移動し、`python3 ../src/tests/keys.py shot=screen` で画面をPPM形式で取得します。`python3 ../src/tests/keys.py alt+n` でメモ、`python3 ../src/tests/keys.py 'line=free -m'` で端末に入力します。試験用SSH接続先は `test@10.0.2.100` です。ゲストを通常終了させた後、仮想SSDへ導入済みなら `usb` を `ssd` に変えて再起動します。`live` は仮想光学ドライブです。
