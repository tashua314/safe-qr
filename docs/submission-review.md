# SafeQR 1.0（1）提出前の確認

2026年12月30日。**申請前の準備を完了。アプリの登録、アップロード、TestFlight配信、審査提出、公開は行っていない。** 申請内容を確認してから進める。

## 提供方針

| 項目 | 用意した内容 |
|---|---|
| 目的 | QRコードの行き先を確認し、気になる場合に開く前に引き返せる。[評価指標と集計範囲](product-metrics.md) |
| 名称・配布 | SafeQR、ユーティリティ、日本語、日本のみ、無料、Apple標準使用許諾契約。ログイン・広告・アプリ内課金なし |
| 運営・対象 | TechGuide合同会社。iOS・iPadOS 18.5以降。Bundle ID は jp.techguide.SafeQR |
| ストア原稿 | [掲載文と審査メモ](app-store-description.md)・[入力項目](app-store-metadata.json)。審査用の氏名・電話・メールは非公開のまま。日本語掲載文は採用済み。英語は参考訳 |
| 画像 | [採用版の6枚](store-artwork-v4/README.md)。iPhoneとiPad各3枚を「QRにかざす → 注意が出たら戻る → 履歴を見返す」の順で掲載 |
| 適用条件 | 収益化・広告・集客目的で使わない方針を[Googleの利用条件](https://developers.google.com/safe-browsing/reference/Appropriate.Usage)と照合。Googleの個別承認を意味しない。用途を変える前にWeb Risk移行を含めて再検討 |
| 案内 | [サポート](https://techguide.jp/safeqr/)・[ポリシー](https://techguide.jp/safeqr/privacy/)・[問い合わせ](https://techguide.jp/contact/?category=other&subject=SafeQR)・[Apple標準EULA](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)はHTTP 200を確認。設定からポリシー・問い合わせ・Apple標準EULAを開ける |

## ビルドの確認

ビルドしたアプリのソースは `f063b7619fab71001557cae04c363f0455aae753`。成果物はローカルのリポジトリ直下の `.artifacts/2026-12-30/` に保存した。署名情報やAPIキーが含まれるため、Gitには含めない。

| パス | 用途・検証結果 |
|---|---|
| `AppStore/SafeQR.ipa` | 提出候補。Xcode 27.2でApp Store Connect用に書き出し。展開後にApple Distribution署名をmacOSで検証した。対象ID一致、デバッグ不可、特定端末への限定なし。配布プロファイルの期限は2027-12-30 |
| `SafeQR.xcarchive` | 上記の元となる署名済みRelease。通常版の識別子・本番キーの一致、UserDefaultsの必須理由CA92.1、Core Data旧・新モデルの同梱を確認 |
| `Development/SafeQR.ipa` | 通常版IDの開発用IPA。提出には使わない |
| `SafeQR-QA-Final.xcarchive` | 実機計測用の別アプリ。jp.techguide.SafeQR.ReviewQA、外部APIキーなし。通常版を上書きしない |

配布用IPAのSHA-256は `602ade9422fddddf2875764ed97c54336b60be8b93b5f0ab588aefbae760f8f9`。ローカルでの検証結果であり、Apple側での取込検証は未実施。

## 申請前の確認結果

1. **App Privacy**。[データ種別ごとの入力方針](app-store-questionnaire-draft.md)は「収集あり・トラッキングなし」。問い合わせと自社の固定ページ、任意の安全性照会・サイト名取得を含めた。Googleの照会記録の保持期間は公表資料から確定できず、申告に含めた。端末内の件数は開発者に送らない。
2. **公開ページ**。2026-12-30版の[ポリシー](https://techguide.jp/safeqr/privacy/)と[サポート](https://techguide.jp/safeqr/)で、履歴の回数、集計のリセット、リンクを開く条件、外部通信を案内した。SafeQRの2ページと専用の問い合わせフォームをGA4の対象から外した。[実装との照合記録](privacy-policy-draft.md)
3. **掲載・審査資料**。承認済み日本語と画像6枚を照合した。審査用の[qr-caution.png](app-review/qr-caution.png)は別添。復号した文字列 `https://paypal.example.invalid` と[審査メモ](app-store-description.md)が一致する。画像は[一覧](store-artwork-v4/overview.png)で確認できる。
4. **配布候補の固定**。[PR #49](https://github.com/tashua314/safe-qr/pull/49)をレビューと[CI](https://github.com/tashua314/safe-qr/actions/runs/52678212210)の完了後に統合。mainの `b57944e17fd1d3f05e4f2bcf0b142b2be3d08220` におけるアプリのソースとIPA作成時のソースは同一。署名とハッシュを再検証した。[検証記録](release-validation.md)

iPhone 12 Proでカメラ準備を5回計測し、全て1秒未満。10分待機中のCPU高止まりは再現しなかった。実機VoiceOverは今回見送り、対応確認済みの表示はしない。

## 次にApp Store Connectで行うこと

- 再サインイン後に法人名義、契約・権限、アプリの既存登録と名称の空きを確認。作成前に開発者表示名とSKUを決める。初回のSKU案は `SAFEQR-IOS-001`。既存登録がある場合は重複作成しない。
- 登録の了解後に上記の掲載情報、プライバシー、価格・地域、権利、年齢、非公開の審査連絡先と添付を設定する。自由なWeb閲覧は「あり」。最終レーティングは画面で確認する。
- アップロードの了解後に1.0（1）を送信。取込状態と警告を確認し、ビルドを選択する。IPAの `ITSAppUsesNonExemptEncryption` は未設定。[輸出コンプライアンス](https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance/)の質問にはHTTPSとAppleのCryptoKitの使用状況を確認して回答する。
- 初回は審査後の手動公開を推奨。公開方法を決め、提出の了承を得てから審査へ送信する。
