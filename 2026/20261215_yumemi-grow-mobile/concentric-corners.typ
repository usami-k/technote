#import "@preview/touying:0.8.0": *
#import themes.stargazer: *
#import "@preview/cetz:0.4.2"
#show: stargazer-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: "端末の角丸とUIの角丸のはなし",
    subtitle: "iPhone DuoとConcentricRectangle",
    author: "宇佐見公輔",
    date: datetime(year: 2026, month: 12, day: 15),
    logo: image("images/usami-k.jpeg"),
  ),
)
#set text(font: ("DejaVu Sans", "BIZ UDGothic"))
#show raw: set text(font: ("0xProto", "BIZ UDGothic"))
#show raw.where(block: false): set text(fill: rgb("#005bac").darken(60%))
#show raw.where(block: true): set block(
  fill: rgb("#005bac").lighten(90%),
  inset: 1em,
)
#show link: it => if type(it.dest) == str { underline(it) } else { it }
#show math.equation: set text(font: ("DejaVu Math TeX Gyre", "BIZ UDGothic"))

#let screen-color = black
#let ui-color = rgb("#34c759")
#let gap-color = rgb("#d70015")

// 左下の角を原点に置き、外側の角丸（半径 outer）と、d だけ内側の角丸（半径 inner）を描く
#let corner-figure(
  outer: 32,
  inset: 8,
  inner: 32,
  label: none,
  unit: 0.075cm,
) = cetz.canvas(
  length: unit,
  {
    import cetz.draw: *
    let size = 64
    let s2 = calc.sqrt(2)
    line((0, size), (0, outer), stroke: 2pt + screen-color)
    arc(
      (0, outer),
      start: 180deg,
      stop: 270deg,
      radius: outer,
      stroke: 2pt + screen-color,
    )
    line((outer, 0), (size, 0), stroke: 2pt + screen-color)

    let c = inset + inner
    line((inset, size), (inset, c), stroke: 2pt + ui-color)
    arc(
      (inset, c),
      start: 180deg,
      stop: 270deg,
      radius: inner,
      stroke: 2pt + ui-color,
    )
    line((c, inset), (size, inset), stroke: 2pt + ui-color)

    let p-outer = outer - outer / s2
    let p-inner = c - inner / s2
    line(
      (p-outer, p-outer),
      (p-inner, p-inner),
      stroke: 1.5pt + gap-color,
      mark: (start: "|", end: "|"),
    )
    let gap = (p-inner - p-outer) * s2
    content(
      (p-inner + 4, p-inner - 2),
      anchor: "west",
      text(fill: gap-color, size: 0.8em)[#calc.round(gap, digits: 1) pt],
    )
    line((size - 6, 0), (size - 6, inset), stroke: 1pt + gap-color)
    content(
      (size - 4, inset / 2),
      anchor: "west",
      text(fill: gap-color, size: 0.8em)[#inset pt],
    )
    if label != none {
      content((size / 2, size + 6), label)
    }
  },
)

#let screenshot(path, height: 30%) = box(
  stroke: 0.5pt + gray,
  image(path, height: height),
)

#title-slide()

== 自己紹介

#grid(
  columns: (5fr, 4fr, 2fr),
  gutter: 1.5em,
  [
    === 宇佐見公輔（うさみこうすけ）
    - iOSアプリエンジニア

    === 近況
    - iPhone Duoが届いた
    - Claude認定資格を取得した
  ],
  image("images/iphone-duo.jpeg"),
  image("images/usami-k.jpeg"),
)

#outline-slide()

= iPhone Duoの端末の角丸

== iPhone Duoの端末の形状

#let duo-height = 5.5cm
#let duo-body(width, radius, screen-radius, hinge: false) = box({
  rect(
    width: width,
    height: duo-height,
    radius: radius,
    fill: luma(50),
    inset: 0.18cm,
    rect(width: 100%, height: 100%, radius: screen-radius, fill: luma(225)),
  )
  if hinge {
    place(center + top, line(
      length: duo-height,
      angle: 90deg,
      stroke: (paint: gap-color, thickness: 1.5pt, dash: "dashed"),
    ))
  }
})

#align(center, grid(
  columns: (auto, auto),
  gutter: 4em,
  align: bottom,
  duo-body(
    duo-height / calc.sqrt(2),
    (left: 0cm, right: 0.6cm),
    (left: 0.06cm, right: 0.42cm),
  ),
  duo-body(duo-height * calc.sqrt(2), 0.6cm, 0.42cm, hinge: true),
))

- 左図：閉じた状態。左側の角は直角に近い、右側の角は丸みがある
- 右図：開いた状態。外周の4つの角は丸い
- なお、画面の縦横比はおよそ $1 : sqrt(2)$ で、閉じても開いても同じくらいの縦横比

== 画面の角の丸みは複数の種類がある

#align(center, grid(
  columns: (auto, auto),
  gutter: 3em,
  align: horizon,
  box(fill: black, inset: 0.5em, image(
    "images/corner-radii-measure.png",
    height: 55%,
  )),
  box(fill: black, inset: 0.5em, image(
    "images/inner-corner-radii-measure.png",
    height: 55%,
  )),
))

- 実際のiOSの画面の角も、端末の形に沿う
- 閉じた状態：左側の角は直角に近い、右側の角は丸い
- 開いた状態：4つの角が同じ丸み

#let zoom-mark-color = orange

#let zoom(path, image-size-px, left-px, top-px, crop-px: 200, out: 5cm) = {
  let scale = out / crop-px
  box(
    clip: true,
    width: out,
    height: out,
    stroke: 1.5pt + zoom-mark-color,
    place(
      top + left,
      dx: -left-px * scale,
      dy: -top-px * scale,
      box(
        width: image-size-px.at(0) * scale,
        height: image-size-px.at(1) * scale,
        image(path, width: 100%, height: 100%),
      ),
    ),
  )
}

#let marked-screenshot(path, image-size-px, height, crops, crop-px: 200) = {
  let scale = height / image-size-px.at(1)
  box(stroke: 0.5pt + gray, {
    image(path, height: height)
    for (left-px, top-px) in crops {
      place(top + left, dx: left-px * scale, dy: top-px * scale, rect(
        width: crop-px * scale,
        height: crop-px * scale,
        stroke: 1.5pt + zoom-mark-color,
      ))
    }
  })
}

#let maps-outer = ("images/maps-outer-full.png", (687, 1000))
#let maps-inner = ("images/maps-inner-full.png", (1000, 703))
#let maps-outer-crops = ((0, 800), (487, 800))
#let maps-inner-crops = ((0, 0), (0, 503))

== 実際のアプリ：マップ（閉じた状態）

#align(center, grid(
  columns: (auto, auto, auto),
  column-gutter: (2em, 0.5em),
  align: bottom,
  marked-screenshot(..maps-outer, 9cm, maps-outer-crops),
  ..maps-outer-crops.map(((x, y)) => zoom(..maps-outer, x, y, out: 4.5cm)),
))

- シートの左下と右下で丸みが異なる

#text(
  size: 0.7em,
)[会社の同僚にこのことを教えてもらったのが、今回の内容を話すきっかけになった。]

== 実際のアプリ：マップ（開いた状態）

#align(center, grid(
  columns: (auto, auto),
  column-gutter: 2em,
  align: horizon,
  marked-screenshot(..maps-inner, 7.5cm, maps-inner-crops),
  grid(
    row-gutter: 0.3cm,
    ..maps-inner-crops.map(((x, y)) => zoom(..maps-inner, x, y, out: 3.6cm)),
  ),
))

- 画面の左上・左下の角に沿う

= 標準のシート

== 標準のシートを表示する

#grid(
  columns: (auto, 1fr),
  gutter: 1.5em,
  align: horizon,
  screenshot("images/sheet-system-full.png", height: 85%),
  [
    iPhone Duoを閉じた状態で、標準のシートを出す。

    ```swift
    .sheet(isPresented: $isPresented) {
        SheetContent()
            .presentationDetents([.medium])
    }
    ```

    - 画面の端から少し離れて浮く
    - 下の角が画面の角に沿う

    何も考えなくてもちゃんとできている。
  ],
)

== 下の角が画面の角と同心になる

#grid(
  columns: (1fr, 1fr),
  align: center,
  gutter: 1em,
  screenshot("images/sheet-system-hinge.png", height: 50%),
  screenshot("images/sheet-system-outer.png", height: 50%),
)

- 閉じた状態では、左（ヒンジ側）と右で画面の角の形が違う
- シートは、それぞれの角に合わせた形をとる

== 開いた状態では形まで変わる

#grid(
  columns: (1.3fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  screenshot("images/inner-sheet-system-full.png", height: 60%),
  [
    - 開くと、シートは画面の中央に浮くカードの形になる
    - 画面の角から離れるので、画面の角には合わせない
    - アプリのコードは同じまま
  ],
)

== Appleの案内：まず標準を使う

- 新しいデザインに対応する一番よい方法は、標準のアプリ構造・ツールバー・検索の配置・コントロールを使うこと
- シートやポップオーバーなど、システムが提供する要素は、画面の角に合わせる処理を自動で行う
- 画面の角に自前のUIを合わせるときは、Concentricity APIを使う

#text(size: 0.7em)[
  #link("https://developer.apple.com/videos/play/wwdc2025/323/?time=1069")[WWDC25: Build a SwiftUI app with the new design（17:49〜）] /
  #link("https://developer.apple.com/documentation/swiftui/concentricrectangle")[ConcentricRectangle] /
  #link(
    "https://developer.apple.com/videos/play/tech-talks/111461/?time=258",
  )[Tech Talk: Prepare your app for iPhone Duo（4:18〜）]
]

= なぜ同心円なのか

== 半径をそのままにすると、角だけ隙間が広がる

#grid(
  columns: (auto, 1fr),
  gutter: 2em,
  align: horizon,
  corner-figure(inner: 32, unit: 0.1cm),
  [
    画面の角丸の内側に、8 ptの余白で背景を置く。

    - 内側の半径も32 ptにすると、辺の隙間は8 ptのまま、角の隙間は約11.3 ptに広がる
    - 内側の円の中心が、外側の円の中心から斜めにずれるため
  ],
)

== 同心にすると、角でも隙間が8 pt

#grid(
  columns: (auto, 1fr),
  gutter: 2em,
  align: horizon,
  corner-figure(inner: 24, unit: 0.1cm),
  [
    - 内側の半径を32 − 8 = 24 ptにすると、内外の円弧が中心を共有する（同心円）
    - 辺と角のどちらも、隙間は8 pt

    // textlint-disable ja-technical-writing/ja-no-mixed-period
    #box(
      fill: rgb("#005bac").lighten(90%),
      inset: 0.8em,
    )[内側の半径 $=$ 外側の半径 $-$ 余白]
    // textlint-enable ja-technical-writing/ja-no-mixed-period
  ],
)

#text(size: 0.7em)[
  Appleも、concentricな形は親の半径からpaddingを引いて半径を決める、と説明している。
  #link(
    "https://developer.apple.com/videos/play/wwdc2025/356/?time=222",
  )[WWDC25: Get to know the new design system（3:42〜）]
]

= 自分で再現しようとすると

== 固定の半径で作る

```swift
VStack {
    Spacer()
    SheetContent()
        .background(
            RoundedRectangle(cornerRadius: 32).fill(.green)
        )
}
.padding(8)
.ignoresSafeArea()
```

- 標準のシートを使わず、同じ位置にシート風のビューを置く
- 画面の端から8 pt、半径32 pt。中の「決定」ボタンは半径12 pt

== 結果：角が画面に沿わない

// textlint-disable ja-technical-writing/ja-no-mixed-period
#grid(
  columns: (auto, 1fr, 1fr),
  align: horizon + center,
  gutter: 1em,
  [], [左下（ヒンジ側）], [右下],
  [標準],
  screenshot("images/sheet-system-hinge.png", height: 21%),
  screenshot("images/sheet-system-outer.png", height: 21%),

  [固定32 pt],
  screenshot("images/sheet-fixed-hinge.png", height: 21%),
  screenshot("images/sheet-fixed-outer.png", height: 21%),
)

// textlint-enable ja-technical-writing/ja-no-mixed-period

- ヒンジ側：白い隙間が角で広がる
- 右側：緑が画面の丸みに近づきすぎる

#text(size: 0.7em)[
  WWDC25では、窮屈（pinched）や広がりすぎ（flared）に見える角への注意を促している。
  #link(
    "https://developer.apple.com/videos/play/wwdc2025/356/?time=319",
  )[WWDC25: Get to know the new design system（5:19〜）]
]

== 「外側 $-$ 余白」を自分で計算する

```swift
let displayRadius: CGFloat = 59   // 画面の角の半径（計測値）
let sheetRadius = displayRadius - 8          // 51
let buttonRadius = sheetRadius - 16          // 35

RoundedRectangle(cornerRadius: sheetRadius)
```

- 画面の角の半径は、公開APIでは直接取得できない
- 右側の角で計測した59 ptを書き写し、4つの角に使う

== 結果：右下は合い、ヒンジ側は外れる

// textlint-disable ja-technical-writing/ja-no-mixed-period
#grid(
  columns: (auto, 1fr, 1fr),
  align: horizon + center,
  gutter: 1em,
  [], [左下（ヒンジ側）], [右下],
  [固定32 pt],
  screenshot("images/sheet-fixed-hinge.png"),
  screenshot("images/sheet-fixed-outer.png"),

  [自前計算],
  screenshot("images/sheet-manual-hinge.png"),
  screenshot("images/sheet-manual-outer.png"),
)

// textlint-enable ja-technical-writing/ja-no-mixed-period

式は正しいのに、ヒンジ側は固定32 ptより悪くなる。

== 画面の角は1つの値ではない

#grid(
  columns: (1fr, 1fr),
  gutter: 2em,
  [
    === 閉じた状態
    - 左（ヒンジ側）：8 pt
    - 右：59 pt

    === 開いた状態
    - 4つの角とも55 pt
  ],
  [
    - 角ごとに違う
    - 開閉で使う画面が変わる
    - 1つの値を書き写すと、どこかで外れる
      - 余白8 ptだと、閉じた状態の51 ptと開いた状態の47 ptで4 ptずれる
  ],
)

#text(
  size: 0.7em,
)[UIKitの `effectiveRadius(corner:)` で、画面の端に置いたビューの角を読んだ値。]

= ConcentricRectangle

== 自前の見た目が必要なら

```swift
ConcentricRectangle(
    topLeadingCorner: .concentric(minimum: .fixed(24)),
    topTrailingCorner: .concentric(minimum: .fixed(24)),
    bottomLeadingCorner: .concentric,
    bottomTrailingCorner: .concentric
)
.fill(.green)
```

- 画面や親の角から、角ごとに半径を決める
- 角から遠い上の角は、そのままだと0になる。`.concentric(minimum:)` で丸みを残す
- UIKitでは `UICornerConfiguration`

== 結果：どちらの角にも沿う

// textlint-disable ja-technical-writing/ja-no-mixed-period
#grid(
  columns: (auto, 1fr, 1fr, 1fr),
  align: horizon + center,
  gutter: 0.8em,
  [], [固定32 pt], [自前計算], [ConcentricRectangle],
  [左下],
  screenshot("images/sheet-fixed-hinge.png", height: 27%),
  screenshot("images/sheet-manual-hinge.png", height: 27%),
  screenshot("images/sheet-concentric-hinge.png", height: 27%),

  [右下],
  screenshot("images/sheet-fixed-outer.png", height: 27%),
  screenshot("images/sheet-manual-outer.png", height: 27%),
  screenshot("images/sheet-concentric-outer.png", height: 27%),
)

// textlint-enable ja-technical-writing/ja-no-mixed-period

#text(
  size: 0.7em,
)[Xcode 27.2、iPhone Duoシミュレータ（iOS 27.2）、閉じた状態。]

== APIがしている計算

8 pt内側に置いたビューの角の半径を読むと、次のようになる。

#grid(
  columns: (1fr, 1fr),
  gutter: 2em,
  [
    === 閉じた状態
    - 左：$8 - 8 = 0$
    - 右：$59 - 8 = 51$

    === 開いた状態
    - 4つの角とも $55 - 8 = 47$
  ],
  [
    - 角ごとに外側の半径から余白を引き、負なら0
    - 開閉しても、コードは変えなくてよい
  ],
)

#text(size: 0.7em)[
  UIKitの説明でも、コンテナの角から離すと半径が小さくなり、同心を保つとしている。
  #link(
    "https://developer.apple.com/videos/play/wwdc2025/284/?time=1268",
  )[WWDC25: Build a UIKit app with the new design（21:08〜）]
]

== 標準のシートの中でも使う

#grid(
  columns: (3fr, 1fr),
  gutter: 1em,
  align: horizon,
  text(size: 0.72em)[
    ```swift
    Text("決定")
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(
            ConcentricRectangle(
                topLeadingCorner: .concentric(minimum: .fixed(12)),
                topTrailingCorner: .concentric(minimum: .fixed(12)),
                bottomLeadingCorner: .concentric(minimum: .fixed(4)),
                bottomTrailingCorner: .concentric(minimum: .fixed(4))
            )
            .fill(.green)
        )
    ```
  ],
  stack(
    spacing: 0.5em,
    screenshot("images/sheet-system-hinge.png", height: 28%),
    screenshot("images/sheet-system-outer.png", height: 28%),
  ),
)

- シートの下端のボタンは、シートの角と中心を共有すべき
- 右下の半径は、$51 - 16 = 35$ pt
- 左下（ヒンジ側）は計算すると0になるので、最小4 ptで少しだけ丸める

#text(size: 0.7em)[
  #link(
    "https://developer.apple.com/videos/play/wwdc2025/323/?time=1022",
  )[WWDC25: Build a SwiftUI app with the new design（17:02〜）]
]

= まとめ

== まとめ

- まず標準のシートを使う。画面の角と同心に表示され、画面に応じて形も変わる
- 余白を一定にする条件は同心：内側の半径は外側 $-$ 余白
- 半径を固定したり自前で計算したりしない。画面の角は角ごと・画面ごとに違う
- 自前の見た目や、シートの中身を角に合わせるときは `ConcentricRectangle`
