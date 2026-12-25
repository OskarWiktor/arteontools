# baserCMS 5用 ArteonToolsプラグイン

[arteontools.com](https://arteontools.com/ja/uijetto)の無料ツールを、固定ページやブログ記事にショートコードで表示するプラグインです。pxとremの変換、cmやmmとピクセルの変換、ポイントとピクセルの変換など、日本語のツールは12種類あります。英語など17言語のツールも表示できます。

## インストール

1. [`ArteonTools-basercms-1.0.0.zip`](https://github.com/OskarWiktor/arteontools/raw/main/downloads/ArteonTools-basercms-1.0.0.zip)をダウンロードし、`ArteonTools`フォルダを`plugins/`に置きます。
2. 管理画面の「プラグイン管理」で**ArteonTools**をインストールします。

## 使い方

「プラグイン管理」の下にある**ArteonTools**を開き、ツールと見た目を選びます。表示されたショートコードをコピーして、固定ページやブログ記事に貼り付けてください。

```
[ArteonTools.tool px-to-rem]
[ArteonTools.tool cm-to-px-dpi,theme|dark,color|1a73e8]
```

| オプション | 値 |
| --- | --- |
| `lang` | `ja`、`en`、`de`などの言語コード。省略するとサイトの言語になり、その言語にないツールは英語で表示します。 |
| `theme` | `light`、`dark`、`auto` |
| `color` | `default`、`blue`、`violet`、`red`、`orange`、`pink`、`graphite`、または`1a73e8`のような6桁のカラーコード |
| `corners` | `rounded`、`square` |
| `text` | `normal`、`large` |
| `border` | `yes`、`no` |
| `credit` | `yes`にすると、ツールの下に紹介ページへのリンクを1行表示します。初期設定では表示しません。 |
| `height` | 読み込み前の高さ（200から3000までのピクセル数）。読み込み後は自動で調整します。 |

間違った値は無視し、初期値を使います。ツールの名前が間違っている場合は何も表示せず、ページのソースにコメントを残します。

ツールはarteontools.comから読み込むiframeの中で動き、計算は閲覧者のブラウザで行います。アカウントやAPIキーは必要ありません。

baserCMS 5.4.3とPHP 8.3で動作を確認しています。

## ライセンス

[MIT](ArteonTools/LICENSE)
