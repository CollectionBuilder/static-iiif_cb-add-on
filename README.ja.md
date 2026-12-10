# static-iiif_cb-add-on

CollectionBuilder-CSV のアドオン: 静的 IIIF

このリポジトリは、CollectionBuilder-CSV（CB-CSV）のコレクションを、画像サーバなしで IIIF として公開し、資料を IIIF ビューアで見せるためのテンプレートファイルを提供します。このフォルダ構成のまま、CB-CSV のリポジトリにそのままコピーして使います。

*注: そのまま使えるのは CB-CSV だけです。ほかのテンプレートには対応していません。*

[English (README.md)](README.md)

## 静的 IIIF

[IIIF](https://iiif.io/) は、文化資源の画像を共有するための国際的な規格です。IIIF の *マニフェスト* は、1 件の資料とその画像を記述したファイルです。マニフェストの URL があれば、どの IIIF ビューア（[Universal Viewer](https://universalviewer.io/)、[Mirador](https://projectmirador.org/)）や道具でも、その資料を開けます。

CollectionBuilder は、ほかの機関が公開しているマニフェストを表示することはできます。このアドオンは、自分の資料のマニフェストを、サイトのビルド時に、手元のメタデータの CSV から作ります。

- **マニフェスト**（[IIIF Presentation 3](https://iiif.io/api/presentation/3.0/)）を、資料ごとに `/iiif/3/<objectid>/manifest.json` に作ります。資料の画像は CollectionBuilder と同じ決まりで探します。資料の `object_location`、複合資料なら各子行の `object_location` を、CSV の順に使います。列を足す必要はありません。`_data/config-metadata.csv` のほかの項目は、マニフェストの metadata になります。
- **資料ページのレイアウト**。マニフェストを Universal Viewer で表示し、マニフェストへのリンクと、Mirador で開くボタンを付けます。
- **大きな画像の拡大（任意）**。Rake タスクが [IIIF Image API](https://iiif.io/api/image/3.0/) のレベル 0 のファイル（決まった数種の大きさと、長辺 4000px を超える画像のタイル）を作ります。地図や絵巻をビューアで拡大できます。中身はただのファイルなので、GitHub Pages でもふつうの Web サーバでも置けます。
- **ほかの IIIF サーバの画像**（図書館や大学のもの）も使えます。`object_location` に、その画像の `info.json` の URL を書きます。

処理をしているのは [static_iiif](https://github.com/nakamura196/static_iiif) というライブラリの Jekyll プラグインと Rake タスクです。`_plugins/static_iiif/` に写してあるので、gem を入れる必要はありません。設定の一覧は、その README にあります。

このアドオンに入っているもの:

| ファイル | 役割 |
| --- | --- |
| `_layouts/item/iiif.html` | 資料ページのレイアウト。資料のマニフェストを Universal Viewer で表示し、ダウンロードのボタンを付ける |
| `_includes/feature/iiif-viewer.html` | 任意のマニフェストを表示する Universal Viewer。資料ページでもふつうのページでも使える |
| `rakelib/generate_iiif.rake` | `rake generate_iiif`。拡大用のレベル 0 の画像ファイルを作る（任意）。`rake iiif_sizes`。ほかの IIIF サーバの画像の大きさを読む |
| `_plugins/static_iiif/` | static_iiif ライブラリの写し（[写したライブラリ](#写したライブラリ) を参照） |

## 使い方

CB-CSV のプロジェクトに足す:

- CollectionBuilder-CSV のプロジェクトを用意します（既にあるものでも構いません）。
- このアドオンを手元に落とします（「Code」>「Download ZIP」を押し、展開します）。
- アドオンの中身（「README.md」「README.ja.md」「CLAUDE.md」「LICENSE」と「.github」フォルダ以外のすべてのファイルとフォルダ）を、CollectionBuilder-CSV のプロジェクトにコピーします。フォルダ構成は CB-CSV と同じなので、新しいファイルが正しい場所に足されます（既存のファイルを消したり上書きしたりしないでください）。
- ほかに必要な作業はありません。`Gemfile` は書き換えません（[既存ファイルへの変更](#既存ファイルへの変更) を参照）。

あとはいつもどおりビルドします。マニフェストは `_site/iiif/3/` に書き出されます。

### 資料ページに使う

メタデータの CSV で、ビューアで見せたい資料の `display_template` を `iiif` にします。

```
objectid,parentid,title,object_location,display_template
map001,,構内図,/objects/map001.jpg,iiif
```

複合資料では、親の行を `iiif` にします。子の行の display_template はそのままで構いません。

マニフェストが作られるのは、サイトの `objects` フォルダに画像がある資料です。`manifest` の欄（ほかで公開されているマニフェスト）がある資料は、そちらを表示します。どちらも無い資料は、`image` レイアウトと同じ表示になります。

複合資料では、`items/<資料>.html#<子の objectid>` へのリンク（検索の頁が子の行に付ける形）で開くと、ビューアはその子の画像を表示します。

### ふつうのページに埋め込む

どのページでも、資料の `objectid` か、任意のマニフェストの URL を渡して使えます。

```liquid
{% include feature/iiif-viewer.html objectid="map001" %}
{% include feature/iiif-viewer.html manifest="https://iiif.wellcomecollection.org/presentation/v3/b18035723" height="500" id="uv2" %}
```

指定できる項目は「_includes/feature/iiif-viewer.html」の冒頭のコメントにあります。

### 大きな画像を拡大できるようにする（任意）

この手順をしなくても、マニフェストは画像ファイルそのものを指します。ふつうの写真ならそれで足ります。大きな画像（地図、絵巻、細かい字の見開き）があるときは、libvips のコマンド（macOS は `brew install vips`、Ubuntu は `apt-get install libvips-tools`）を入れて、次を実行します。

```sh
rake generate_iiif
```

`objects/` の画像のうち、メタデータの CSV の `object_location` に書かれている画像ごとに `objects/iiif/3/<名前>/` ができます（CSV に載っていないテンプレートのサンプル画像は飛ばします）。このフォルダもコミットします（CB-CSV の `.gitignore` には最初から `objects/` が入っているので、その行を消すか `git add -f objects/` を使ってください）。画像を足したら、もう一度実行します（作成済みの画像は飛ばします）。次のビルドから、マニフェストはこのフォルダを使います。

指定できる項目は「rakelib/generate_iiif.rake」の冒頭のコメントにあります。タイルはファイルの数が多くなります。置き場所の容量の上限（GitHub Pages は 1GB）に近いときは、`du -shL _site` で大きさを測ってください。

### ほかの IIIF サーバの画像を使う（任意）

画像が既に IIIF の画像サーバにあるときは、`object_location` に各画像の `info.json` の URL を書きます（資料の行、または複合資料の各子行）。

```
objectid,parentid,title,object_location,display_template
doc001,,書状,https://images.example.org/iiif/2/doc001_0001/info.json,iiif
```

マニフェストには画像の大きさが要るので、一度だけ info.json を読みます。

```sh
rake iiif_sizes
```

`_iiif/services.csv` ができるので、コミットします。画像を足したら、もう一度実行します（新しい画像だけを読みます）。ビルドのときに、空の `image_small` と `image_thumb` もサーバの画像で埋めるので、CollectionBuilder のほかの部分（一覧のカード、ダウンロードのボタン）もそのまま動きます。

## 既存ファイルへの変更

ありません。ライブラリは `_plugins/static_iiif/` から読み込まれます。Rake タスクは `rake` を使いますが、CB-CSV の `Gemfile` に最初から入っています。

**このアドオンの以前の版から更新するとき**: 以前の版では `Gemfile` に `static_iiif` の gem を書く手順がありました。その行（`group :jekyll_plugins do ... gem 'static_iiif' ... end` の部分）を消し、`bundle install` を実行してください。残すと、Jekyll がライブラリを 2 回読み込みます。

`_config.yml` の変更は不要です。CollectionBuilder-CSV のサイト（`_data/config-metadata.csv` があるサイト）では、`summary: description`、`rights: rightsstatement`、`homepage: items/%{objectid}.html`、`provider: true`、`metadata_skip: [title, description, rightsstatement]` が既定で使われます（`_config.yml` に `lang:` があれば、それが項目名の言語になります）。

項目名（`_data/config-metadata.csv` の `display_name`）の言語やほかの設定を変えたいときだけ、`_config.yml` に書きます。

```yaml
static_iiif:
  manifests:
    language: ja
```

指定できる設定の一覧は、[static_iiif の README](https://github.com/nakamura196/static_iiif#images-in-the-site) に説明があります。

マニフェストには、IIIF の決まりにより、サイトの完全な URL（`_config.yml` の `url` と `baseurl`）が入ります。公開する前に `url` を設定してください。`jekyll serve` は自動で `http://localhost:4000` を使います。ブラウザでもこのアドレスで開いてください。`127.0.0.1` で開くと、ビューアが別のアドレスを読みに行ってしまいます。

## 写したライブラリ

`_plugins/static_iiif/` は [static_iiif](https://github.com/nakamura196/static_iiif) gem の写しです。版はその中の `README.md` に書いてあります。このフォルダのファイルは直さないでください。直したいところがあれば、static_iiif に issue か pull request を送ってください。更新するときは、このアドオンの新しい版の同じフォルダと丸ごと入れ替えます（static_iiif を手元に置いて `ruby script/vendor_jekyll.rb <サイトのフォルダ>` を実行しても同じです）。プルリクエストのたびに、`copies` のワークフロー（`.github/workflows/copies.yml`）が、写しがその版の gem と同じかを確かめます。

## 使用例

- [cb-theme-test](https://nakamura196.github.io/cb-theme-test/)（[リポジトリ](https://github.com/nakamura196/cb-theme-test)）: CB-CSV のデモのコレクションに同じ設定を足したもの。複合資料 [demo_013](https://nakamura196.github.io/cb-theme-test/items/demo_013.html) が `iiif` レイアウトです。マニフェストは [/iiif/3/demo_013/manifest.json](https://nakamura196.github.io/cb-theme-test/iiif/3/demo_013/manifest.json) にあります。デモのデータの画像は大半がほかのサイトにあるので、いくつかを `objects/` に写してあります。
- [cb-ja-demo](https://nakamura196.github.io/cb-ja-demo/)（[リポジトリ](https://github.com/nakamura196/cb-ja-demo)）: 日本語と英語のコレクション。大きな地図をタイルで見せています。

## ライセンス

コード: MIT（[LICENSE](LICENSE) を参照）。
文書（この README と README.md）: [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)。
static_iiif ライブラリ（`_plugins/static_iiif/`）は MIT です。Universal Viewer（jsDelivr から読み込み）は MIT です。
