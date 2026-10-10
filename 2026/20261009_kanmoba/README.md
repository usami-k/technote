# KMP in DroidKaigi & iOSDC

関西モバイルアプリ研究会A #10（2026-10-09）での登壇資料。
DroidKaigiとiOSDCで感じたKMPの盛り上がりを、iOSエンジニアの視点から紹介する。

- [公開スライド（Docswell）](https://www.docswell.com/s/usami-k/Z8NDXY-kmp_droidkaigi_iosdc)
- 原稿：`kmp_droidkaigi_iosdc.typ`
- 出力：`kmp_droidkaigi_iosdc.pdf`（バージョン管理対象外）
- 画像：`images/`

## ビルド

このディレクトリで実行する。

```sh
mise trust
mise exec -- fish -c 'source ~/.safe-chain/scripts/init-fish.fish; npm safe-chain-verify; and npm ci'
mise run build
```

原稿を編集した場合は、`mise run format`、`mise run lint`、`mise run build`を順に実行し、PDFのレイアウトを確認する。
