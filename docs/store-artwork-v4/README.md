# App Store掲載画像（採用版）

2026-12-30。iPhone 16 ProとiPad Pro 13インチのSimulatorで撮影したアプリ画面を使用した。[従来案](../store-artwork-v3/README.md)の構成・コピー・写真・背景を残し、警告と履歴の実画面を更新した。生成済みのカメラ写真には使用イメージの表示を残した。2026-12-30に日本語の掲載文と、この6枚の採用を確認した。Appleには未送信。

![iPhoneとiPadの掲載順](overview.png)

| 順序 | iPhone 1320×2868 | iPad 2064×2752 |
|---|---|---|
| QRにかざす | [iPhone 1](iphone-01-camera-story.png) | [iPad 1](ipad-01-camera-story.png) |
| 注意が出たら戻る | [iPhone 2](iphone-02-stop-without-opening.png) | [iPad 2](ipad-02-stop-without-opening.png) |
| 履歴を見返す | [iPhone 3](iphone-03-find-again.png) | [iPad 3](ipad-03-find-again.png) |

[入力キャプチャ](../pr-captures/release-2026-12-30/README.md)は予約済みのテスト用ドメインだけを使用した。iPhoneはダーク、iPadはライト。実際の確認ダイアログと履歴を拡大して掲載し、シミュレーター操作用ボタンは掲載していない。写っている回数はテストデータ。

再出力にはローカルのPlaywrightとChromiumを使い、リポジトリ直下で node docs/store-artwork-v4/render.cjs を実行する。標準以外の実行ファイルを使う場合はCHROMIUM_PATHで指定する。6枚のRGB形式、寸法とハッシュを[manifest.json](manifest.json)に記録する。承認対象は記録したハッシュに一致する6枚。フォント・ブラウザーによって描画が変わるため、再出力時は下書きとして再確認する。


[Appleのスクリーンショット仕様](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)を2026-12-30に再確認した。旧案の1206×2622は中サイズ枠。今回はiPhoneの大画面枠に使える1320×2868でHTMLから描画し、iPadは13インチ枠を用意した。原画面はiPhone 16 Pro、掲載画像は大画面向けの構成で、Pro Max実機で撮影したものではない。提出時にも対象SDKと端末別の必須枠を確認する。
