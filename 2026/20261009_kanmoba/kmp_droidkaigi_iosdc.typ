#import "@preview/touying:0.8.0": *
#import themes.stargazer: *
#show: stargazer-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: "KMP in DroidKaigi & iOSDC",
    author: "宇佐見公輔",
    date: datetime(year: 2026, month: 10, day: 9),
    logo: image("images/usami-k.jpeg"),
  ),
)
#set text(font: ("0xProto", "BIZ UDGothic"))
#show raw.where(block: false): set text(fill: rgb("#005bac").darken(60%))
#show raw.where(block: true): set block(
  fill: rgb("#005bac").lighten(90%),
  inset: 1em,
)
#show link: it => if type(it.dest) == str { underline(it) } else { it }

#title-slide()

== 自己紹介

#grid(
  columns: (2fr, 1fr),
  gutter: 2em,
  [
    === 宇佐見公輔（うさみこうすけ）
    - モバイルアプリエンジニア
    - iOSテックリード

    === 近況
    - DroidKaigi現地参加
    - iOSDC現地参加&スポンサーブース担当
    - FlutterKaigi現地参加予定
  ],
  [
    #align(center, image("images/usami-k.jpeg", width: 55%))
    #align(center, image("images/yumemi.png", width: 55%))
  ],
)

#outline-slide()

= KMPの盛り上がり

== KMP (Kotlin Multiplatform)

- KMP (Kotlin Multiplatform)
  - 共通ロジックは、Kotlinのモジュールとして実装
  - UIは、AndroidとiOSそれぞれのネイティブ実装
    - または、UIもComposeで共通実装（CMP）

- DroidKaigiとiOSDCでKMPの盛り上がりを感じた
  - DroidKaigiで特に多く感じた
  - iOSDCでも意外とあった

== KMP in DroidKaigi

- KMPの話題が多いと感じた
  - 現地でポスターセッションとスポンサーブースを全部まわった
  - トークセッションもできる範囲で行った

- UIはネイティブ実装というパターンが多かった
  - CMPもあったけど多くはない印象

- iOSエンジニアも結構見かけた

== KMP in iOSDC

- DroidKaigiほどじゃないけど、話題には出てくる感じ

- 同僚のトークセッション

#align(center, box(
  stroke: 0.5pt + gray,
  image("images/iosdc-session-yusuga.png", width: 50%),
))

= iOSとKMP

== iOSエンジニアとKMP

- iOSエンジニアはKMPに消極的な印象があった
  - iOSエンジニアはSwift好きが多い
  - KMPのSwiftブリッジに対する不満

- DroidKaigiに来ているiOSエンジニアが思ったより多い
  - KMPを受け入れている、あるいは好んでいる

== 昔のSwiftブリッジ

- スレッドの制約
  - オブジェクトをfreezeしないとスレッドをまたげない

- メモリの扱いが独特

- Objective-C経由のAPIが使いにくい

== いまのSwiftブリッジ

- メモリモデルは既に刷新されている
  - freezeは不要、スレッドの制約もない
  - Objective-Cをまたぐ循環参照だけ注意

- SKIEでAPIが使いやすくなる
  - sealed classがSwiftのenumになる
  - FlowがAsyncSequenceになる

- Swift exportも開発中（まだAlpha）

- とはいえ課題は残っている
  - ビルド時間、Swift 6のstrict concurrencyなど

== AIの後押し

- AIのおかげでKMPへの抵抗感が減った、という話を聞いた
  - Kotlinを書くことのハードルが下がる

- ネイティブ開発できる人が、FlutterやKMPもできるようになっている

- KMPでUIをネイティブにするパターンとも相性がいい
  - AndroidとiOSの仕様差異をAIで調整できる

= まとめ

== まとめ

- 今年はDroidKaigiとiOSDCでKMPの盛り上がりを感じた
- iOSエンジニアのKMPへの抵抗感は下がってきている
- Swiftブリッジの改善とAIの後押しが背景にある
