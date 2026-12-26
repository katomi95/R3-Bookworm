# 再配布の確認記録

対象は公開版 **R3 Bookworm v3.1**。確認日は2026年12月26日。Debian Project やハードウェアメーカーの公式製品ではありません。プロジェクト名は R3 Bookworm とし、他社のロゴは使っていません。[Debian 商標方針](https://www.debian.org/trademark)

## どの部分に何が適用されるか

|対象|条件と配布時の対応|
|---|---|
|独自のスクリプト・設定・テスト・解説・サイトのコード|[MIT](LICENSE)。変更・再配布時も著作権表示と許諾文を残してください。ISO直下とシステムの `/usr/local/share/r3/` にも LICENSE、NOTICE.txt を収録しています。|
|Debian main の413バイナリパッケージ|各パッケージの許諾が適用されます。全件で `/usr/share/doc/パッケージ名/copyright` が読めることを確認しました。共通本文は `/usr/share/common-licenses/`。multiarch の `:i386` はディレクトリ名から外します。|
|Linux、GRUB、GNUツール、ライブラリなど|GPL、LGPL などの条件はファイルごとに異なります。インストール済みバイナリを改変せず、対応するソースとパッチを同じリリースで提供します。カーネルは署名用ソースに加えて本体の `linux 6.1.195-1` を収録しました。|
|ブート領域とISOLINUX|Ubuntu resolute の isolinux と syslinux-common を使用。`syslinux 3:6.04~git20190206.bf6db5b4+dfsg1-3.2ubuntu1` を追加。ISOの `/licenses/` に両方のcopyrightとGPL・LGPL本文を収録しました。|
|日本語入力・書体・画面例|Mozcは辞書なども含め各権利表示に従います。IPAゴシックは未改変で、IPAフォントライセンスv1.0を `/usr/share/doc/fonts-ipafont-gothic/copyright` に保持しました。画面例は公開版の仮想環境で撮影し、そこに映るソフトウェア等の権利は各権利者に帰属します。|
|Intel PRO/Wireless 2200・2915 用ファームウェア|**配布対象外**。Debian `firmware-ipw2x00 20230210-5` のcopyright中の `binary-redist-EULA-Intel-Pro-Wireless`、特に2200・2915用の配布先との合意と全文添付の条件を確認しました。公開ダウンロード時の個別合意を前提にしないため、debも展開済みのファームウェアも除外しています。利用者が[Debianから別途取得](https://packages.debian.org/bookworm/all/firmware-ipw2x00/download)し、条件を確認して選択できます。事前同意は設定しません。|

ISO全体を単一のMITライセンスで再許諾することはできません。パッケージごとの全文と各ソースに同梱された条件が優先です。この記録は配布上の技術的確認で、全ソースの全ファイルを独立に法的鑑定したものではありません。

## 対応ソースの入手と検証

[同じリリース](https://github.com/katomi95/R3-Bookworm/releases/tag/v3.1) で ISO、検査値、独自部分のソース（GitHubの Source code）、第三者ソース3冊を無償で入手できます。[ビルド手順](BUILD.md)もご覧ください。

- [packages.tsv](distribution/packages.tsv) はインストール済みバイナリとソース版の対応表です。269組にLinux本体とSYSLINUXを足した計271組を [sources.tsv](distribution/sources.tsv) から引けます。最後の列は入手元の記録です。
- 3冊はそれぞれ独立したtarです。同一ソースの `.dsc`、原本、Debian等の変更を同じ冊にまとめています。全864ファイルのサイズとSHA-256を署名済み索引に照合し、各 `.dsc` の Checksums-Sha256 に過不足がないことを確認しました。第1冊の `indices/` に検証時の InRelease と main/source/Sources.xz を保存しています。
- 索引は Debian [bookworm](https://deb.debian.org/debian/dists/bookworm/)、[bookworm-security](https://deb.debian.org/debian-security/dists/bookworm-security/)、Ubuntu [resolute](https://archive.ubuntu.com/ubuntu/dists/resolute/) が対象です。検証に使った鍵束は Debian と Ubuntu の archive-keyring。InRelease の有効な署名を gpgv で確認し、そこに記載された SHA-256 とサイズで各索引を検査しました。
- 公開後の検査はリポジトリ直下で `python3 distribution/verify.py /path/to/downloads` を実行します。3冊を展開せず収録ファイルを対応表と照合します。アーカイブ全体は同じリリースの `SHA256SUMS` でも確認できます。チェックサムは破損の検出用です。配布者の独立した電子署名は付けていません。
- 個別のソースを展開するときは、該当する冊を空ディレクトリに一般ユーザーで展開し、`pool/ソース名/` で `dpkg-source -x ファイル名.dsc` を実行します。ビルド要件は各 `debian/control` と `debian/rules` を参照してください。

## 維持方針

ISOと対応するソースを同じリリースで維持し、少なくともバイナリの最終配布から3年間は対応ソースを取得できるようにしてください。ISOを更新するときは新しいタグを作り、旧版とそのソースを保持してください。ミラーや再配布を行う方も提供方法を確認してください。[Debianの配布者向け案内](https://www.debian.org/CD/vendors/legal.ja.html) ・ [GPLv2 第3条](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html#section3) ・ [GPLv3 第6条](https://www.gnu.org/licenses/gpl-3.0.en.html#section6) ・ [MIT](https://opensource.org/license/mit)
