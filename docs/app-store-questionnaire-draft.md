# App Storeの年齢・プライバシーの入力方針

2026-12-30。SafeQR 1.0（1）用。App Store Connectへの入力・公開・審査提出は未実施。年齢の最終値は日本向けの計算結果を確認する。

## 年齢質問の回答案

Appleはアプリ内の自由なWeb閲覧をUnrestricted Web Accessとし、OS26以降の16+、それより前の17+の説明に含める。最終値は実際の回答・OS・配布地域・EULA等に応じて確認する。[Appleの年齢定義](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)、[設定手順](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/)

| 項目 | 現実装からの回答案・根拠 |
|---|---|
| Unrestricted Web Access | あり。任意QRのHTTP(S) URLをSFSafariViewControllerで開く。ドメインの許可リストや年齢制限はない。警告での開封確認は、この機能がないという回答の根拠にならない |
| Parental Controls / Age Assurance | なし。検出強度の設定は利用者自身が変更でき、保護者向けのアクセス管理や年齢確認を行わない |
| User-Generated Content / Social Media | 自前の配信機能はなし。履歴は端末内のみで、公開投稿・フィード・利用者間共有の機能はない。一般Web閲覧の能力は別項で申告する |
| Messaging and Chat / Advertising | 自前のチャット・広告配信はなし。外部Webページの機能とアプリ自身の機能を区別して実際の質問に回答する |
| 粗野な言葉・恐怖、医療/健康、暴力/武器、性的表現、飲酒/喫煙/薬物、賭博、コンテスト、loot box | 自前の収録コンテンツ・ゲーム機能はなし。任意リンク先の内容を一律に安全・全年齢向けと保証する回答にはしない |
| Kids、年齢上書き、EULAの最低年齢 | Apple標準EULAを使う申請方針は利用者確認済み。Kids・年齢上書きや最低年齢は、計算結果と各項目の条件を確認してから決める。現時点で4+やKids向けを設定しない |

根拠：[URL開封処理](../SafeQR/SafeQR/Presentation/ScannerViewController.swift)、[利用者設定](../SafeQR/SafeQR/Services/Settings/SettingsStore.swift)。上表は実装に基づく回答案であり、Appleによる審査・算定結果ではない。

## App Privacyの入力方針

**収集あり、トラッキングなし。** 下表の全項目で利用目的は「アプリの機能」（App Functionality）、ユーザへの関連付けは「あり」、トラッキング目的の使用は「なし」とする。アプリに広告、IDFA取得、第三者のデータと結合する広告計測、データブローカーへの提供はない。安全性判定・不正防止・サポート用の処理を機能の提供として扱う。[Appleのデータ定義と申告基準](https://developer.apple.com/app-store/app-privacy-details/)

| App Store Connectの選択項目 | 対象に含めた情報と理由 |
|---|---|
| 連絡先情報 → 氏名（Name） | 利用者が問い合わせフォームを送信したときの氏名。問い合わせ対応に使用 |
| 連絡先情報 → メールアドレス（Email Address） | 到達性確認・受付通知・返信に使用するアドレス |
| ユーザコンテンツ → カスタマーサポート（Customer Support） | 任意の会社名、件名、問い合わせ種別と本文。本人が入力する相談内容で、カメラ映像や履歴の自動添付はない |
| 閲覧履歴（Browsing History） | サイト名取得をオンにしたときに、表示を許可したHTTPSトップページへ追加で送る要求。端末の全履歴が外部に送られることを意味しない |
| 使用状況データ → 製品の操作（Product Interaction） | アプリから開く固定のサポート関連ページのリクエスト、問い合わせ元の情報。端末内の警告件数や開封許可回数は含めない |
| その他のデータ（Other Data Types） | 任意の外部安全性チェックによるURL候補ハッシュの先頭4バイト、通信・不正防止用のIPアドレスやブラウザー情報。IPから位置の推定や端末の識別をする設定は採用していない |

入力用データは[メタデータの appPrivacy](app-store-metadata.json)に収録した。連絡先と相談は本人と結び付く。その他も収集前の匿名化や要求処理直後の破棄を確認できないため、関連付けを「あり」とした。これは申告に含めるための判断であり、Googleが本人を特定したり、全項目を突合したりしているという調査結果ではない。任意の問い合わせについても申告の省略条件に依存しない。

### 送信先と保存の切り分け

1. **端末内のみ**。画像・動画を保存・送信しない。Core Dataの履歴、設定、件数、端末内のカメラ準備時間と診断ログを開発者のサーバーへ送信しない。端末で完結する分は選択しない。UserDefaultsの[必須理由宣言](privacy-manifest.md)は別途同梱した。
2. **Google Safe Browsing**。初期値はオフ。[照会実装](../SafeQR/SafeQR/Data/Reputation/SafeBrowsingAPIClient.swift)は [v5 hashes.search](https://developers.google.com/safe-browsing/reference/rest/v5/hashes/search) を使う。URL全文、完全ハッシュ、ユーザIDは送信しない。APIキーとBundle IDはアプリの認証用。候補の推測が可能な断片は「その他のデータ」に含める。読み取っただけの候補は未閲覧の場合がある。[Googleの仕様](https://developers.google.com/safe-browsing/reference)ではIPの用途は通信とサービス妨害対策。照会情報のサーバー側保持期間・非識別化は公開資料では確定できなかった。応答の cacheDuration や危険判定を再照会する30分の上限は端末側キャッシュの条件。
3. **任意のWeb閲覧**。利用者が選ぶ任意のサイトの表示は [SFSafariViewController](https://developer.apple.com/documentation/safariservices/sfsafariviewcontroller) を使う。一般のWeb閲覧についてAppleの例外を適用する。アプリが別途行う[サイト名取得](../SafeQR/SafeQR/Data/Metadata/HtmlTitleFetcher.swift)はこの例外の対象から外した。既定オフで、対象は警告のない開封許可済みのHTTPSトップページのみ。リダイレクトは追わない。
4. **固定の自社ページ**。[サポート](https://techguide.jp/safeqr/)・[ポリシー](https://techguide.jp/safeqr/privacy/)・[設定からの問い合わせ](https://techguide.jp/contact/?category=other&subject=SafeQR)と本文の専用フォームはGA4を読み込まない。一般のサイト全体の計測とは分ける。配信のための[AWSのアクセスログ](https://docs.aws.amazon.com/amplify/hosting/userguide/using-access-logs.html)や[Turnstileの不正防止処理](https://developers.cloudflare.com/turnstile/reference/turnstile-privacy-addendum/)まで停止するものではない。
5. **フォーム送信時**。連絡先などは利用者が送信を選んだときに受け取る。設定に応じて自社のメール確認サービスがアドレスの到達性を確認し、Resendが通知・受付メールを扱う。[Resendの保存期間](https://resend.com/docs/knowledge-base/account-quotas-and-limits)と問い合わせ先メールボックスでの保管は別。利用者からの確認・削除の相談は公開フォームで受け付ける。

### 提供条件と見直し

TechGuide合同会社による日本向けの無料アプリ単独の提供。2026-10-16に広告・課金・集客や有償サービスへの誘導に用いない方針を確認し、[Googleの利用条件](https://developers.google.com/safe-browsing/reference/Appropriate.Usage)と照合した。Googleからの個別承認は受けていない。収益目的に変える前にWeb Riskへの移行・検証と申告の見直しを行う。外部事業者の処理、解析タグ、連絡先の扱い、アプリ内の送信範囲が変わる場合も再確認する。
