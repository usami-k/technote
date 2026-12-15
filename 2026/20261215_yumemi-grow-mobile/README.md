# 端末の角丸とUIの角丸のはなし

YUMEMI.grow Mobile #29（2026-12-15）での登壇資料。
iPhone Duoで、標準のシートが画面の角と同心に表示されることを出発点に、シートの角丸を画面の角に沿わせる方法として、標準のシートと`ConcentricRectangle`を紹介する。
角丸を同心にする理由を、角丸の幾何で説明する。

- [公開スライド（Docswell）](https://www.docswell.com/s/usami-k/ZQ26QE-concentric-corners)
- 原稿：`concentric-corners.typ`
- 出力：`concentric-corners.pdf`（バージョン管理対象外）
- 画像：`images/`

## ビルド

このディレクトリで実行する。

```sh
mise trust
mise exec -- fish -c 'source ~/.safe-chain/scripts/init-fish.fish; npm safe-chain-verify; and npm ci'
mise run build
```

原稿を編集した場合は、`mise run format`、`mise run lint`、`mise run build`を順に実行し、PDFのレイアウトを確認する。
