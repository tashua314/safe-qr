# SafeQR 1.0（1）変更後の画面

対象コードは `f063b7619fab71001557cae04c363f0455aae753`。2026年12月30日、Xcode 27.2のXCTest添付から取得。スキャンはSimulatorのテスト用ボタンで再現した。予約済みの .invalid を含むURLとテスト中の件数だけを表示している。外部未確認の試験ではGoogle APIキーの設定を空にした。すべてシミュレーターの動作確認用で、実機カメラの証拠や利用者の実績値には使わない。

| 確認した画面 | iPhone 16 Pro・iOS 26.5 | iPad Pro 13インチ・iPadOS 26.5 |
|---|---|---|
| 注意 | [注意](iphone-caution.png) | [注意](ipad-caution.png) |
| 危険 | [危険](iphone-danger.png) | [危険](ipad-danger.png) |
| 外部未確認 | [確認画面](iphone-unverified.png)・[履歴](iphone-history.png) | [確認画面](ipad-unverified.png)・[履歴](ipad-history.png) |
| 毎回確認 | [設定](iphone-confirm-setting.png)・[警告なし](iphone-confirm.png) | [設定](ipad-confirm-setting.png)・[警告なし](ipad-confirm.png) |
| 利用状況とポリシー | [端末内集計](iphone-usage.png)・[アプリ情報](iphone-privacy.png) | [端末内集計](ipad-usage.png)・[アプリ情報](ipad-privacy.png) |

iPhoneの[読み取り画面](iphone-scanner.png)、[外部チェック説明](iphone-settings.png)、[横向き詳細](iphone-landscape.png)、[履歴削除後](iphone-empty.png)、[カメラ拒否](iphone-camera-denied.png)も確認した。

iPhone SE 第3世代・iOS 18.6はアクセシビリティの最大文字サイズ。[上部のボタンと案内](se-scanner.png)、[設定のスイッチ](se-settings.png)、[危険時の選択肢](se-actions.png)、[横画面の詳細](se-landscape.png)、[外部未確認の履歴](se-history.png)を収録。画面より長い内容はスクロールして操作する。
