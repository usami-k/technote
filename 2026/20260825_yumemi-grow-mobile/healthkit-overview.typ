#import "@preview/touying:0.7.4": *
#import themes.stargazer: *
#show: stargazer-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: "HealthKitのデータ取得の基本",
    author: "宇佐見公輔",
    date: datetime(year: 2026, month: 8, day: 25),
    logo: image("images/Profile_NFT.jpeg"),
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
    - iOSアプリエンジニア
    - ゆめみ（アクセンチュア）

    === 近況
    - DroidKaigiとiOSDCに参加予定
    - 次の技術書典に向けて準備中
  ],
  align(center, image("images/Profile_NFT.jpeg", width: 55%)),
)

== 今日のテーマ：HealthKit

- HealthKit自体は10年以上前からある
- 最近、ヘルスケアに関心がある
- iPhoneやApple Watchでヘルスケア関連のアプリをいくつか使っている
- 個人的にもアプリを作りたくなったのでHealthKitをさわっている

#outline-slide()

= HealthKitの概要

== HealthKitとは

Appleプラットフォームのヘルスケア情報（健康状態やフィットネス記録）のリポジトリを提供する。

- iPhoneやApple Watchで計測されたヘルスケア情報の取得
- ヘルスケア情報の書き込み
- データへのアクセス権限の管理
- データの集計

== 対応OS・デバイス

当初は、iPhoneとApple Watchで利用できた。

- iOS 8以降（2014年）
- watchOS 2以降（2015年）

その後、iPadとApple Visionで利用できるようになった。

- iPadOS 17以降（2023年）
- visionOS 2以降（2024年）

== 直接デバイスデータを読むわけではない

どのデバイスのどのセンサーの情報を得るか、というのを指定する形ではない。

- ヘルスケア情報のためのリポジトリが提供される
- デバイス間の情報同期はiCloud経由で行われ、内容は全体で統合される
- どのデバイスから見ても同じデータが取れる

参考：デバイスからの情報を得たい場合は別のフレームワーク。

- Core MotionはHealthKitを経由せずに歩数などがとれる

= アプリでHealthKitを使う

== HealthKitの有効化

#grid(
  columns: 2,
  gutter: 1em,
  [
    - HealthKitのCapability追加
    - entitlementが生成される
    - App IDで有効化する
  ],
  rect(stroke: gray, image("images/healthkit~dark@2x.png")),
)

== HealthStore

HealthKitを使う前に、現在のデバイスで利用可能か確認する必要がある。MacやiPadOS 16以前のiPadはここではじかれる。

```swift
if HKHealthStore.isHealthDataAvailable() {
    // HealthKitが利用可能
}
```

利用可能であれば、HealthStoreのインスタンスを生成する。このインスタンスは通常アプリ内にひとつだけ生成して利用する。

```swift
let healthStore = HKHealthStore()
```

== アクセス権限のリクエスト

必要なデータタイプを指定してアクセス権限のリクエストを行う。

```swift
try await healthStore.requestAuthorization(toShare: [...], read: [...])
```

ただし権限の状態を表す`HKAuthorizationStatus`は3つしかない。

```swift
case notDetermined
case sharingDenied
case sharingAuthorized
```

- 読み取りの可否を表す値がない
- `requestAuthorization`の成功は、許可を意味しない
- 取得結果が空でも、拒否とデータなしを区別できない

= データの取得

== 取得するデータを指定する

ヘルスケア情報は「データタイプ」ごとに分かれている。取得したいタイプを指定する。

- `HKQuantityType`：数値で表せるもの（歩数、心拍数、体重）
- `HKCategoryType`：区分で表せるもの（睡眠、月経）
- `HKCharacteristicType`：変化しないもの（生年月日、血液型）

```swift
let stepCount = HKQuantityType(.stepCount)
let sleepAnalysis = HKCategoryType(.sleepAnalysis)
```

== サンプルを取得する

データタイプと期間を指定してクエリを組み立てる。

```swift
let period = HKQuery.predicateForSamples(
    withStart: start, end: end, options: []
)
let descriptor = HKSampleQueryDescriptor(
    predicates: [.quantitySample(type: stepCount, predicate: period)],
    sortDescriptors: [SortDescriptor(\.startDate)],
    limit: 100
)
let samples = try await descriptor.result(for: healthStore)
```

== 取得したサンプルから値を取り出す

取得できるのは`HKQuantitySample`で、値そのものではなく`HKQuantity`を持つ。

```swift
let steps = samples.map { $0.quantity.doubleValue(for: .count()) }
```

- 単位を指定して取り出す。合わない単位を渡すと実行時エラーになる
- 歩数なら`count()`、体重なら`gramUnit(with: .kilo)`

== 集計して取得する

サンプルを全件取得して自分で合計する必要はない。集計はHealthKit側でできる。

```swift
let descriptor = HKStatisticsCollectionQueryDescriptor(
    predicate: .quantitySample(type: stepCount),
    options: .cumulativeSum,
    anchorDate: anchorDate,
    intervalComponents: DateComponents(day: 1)
)
let collection = try await descriptor.result(for: healthStore)
let dailySteps = collection.statistics().map { $0.sumQuantity() }
```

1日ごとの歩数のように、区間で区切った集計が得られる。

== サンプル取得と集計の使い分け

- 個々の記録が必要なら`HKSampleQueryDescriptor`
- 合計や平均だけ必要なら統計クエリ

統計クエリは`HKQuantityType`専用で、睡眠などの`HKCategoryType`には使えない。

集計方法はデータタイプの性質で決まり、合わない組み合わせは例外になる。

- 歩数のような累積型は、`.cumulativeSum`
- 心拍数のような離散型は、`.discreteAverage`

= まとめ

== まとめ

- HealthKitはヘルスケア情報のリポジトリを提供する
- データタイプを指定し、Descriptorでクエリを組んで取得する
- 集計はHealthKit側にやらせる
- 読み取り権限の可否は判定できない前提で設計する
