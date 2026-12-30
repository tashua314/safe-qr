# SafeQR ストア掲載文と審査メモ

2026-12-30に日本語掲載文と画像6枚を採用。Appleには未送信。提供はTechGuide合同会社、無料、日本のみ、ユーティリティ、Apple標準EULA。日本語を掲載予定。英語は参考訳。審査連絡先の値は非公開資料だけに保存する。

| 項目 | 日本語 |
|---|---|
| アプリ名 | SafeQR |
| サブタイトル | QRのリンクを開く前に確認 |
| キーワード | QRコード,リーダー,スキャナー,URL,履歴,プライバシー |
| プロモーション | QRコードにカメラをかざすだけ。リンクに気になる点が見つかると、開く前にお知らせ。注意が出たら開かずに戻れます。読み取ったリンクは履歴から見返せます。 |
| サポート | [SafeQR](https://techguide.jp/safeqr/) |
| プライバシー | [プライバシーポリシー](https://techguide.jp/safeqr/privacy/) |

## 日本語

「このQRコード、開いて大丈夫かな？」と思ったら。
SafeQRは、リンクに気になる点が見つかると、開く前に注意をお知らせするQRコードリーダーです。

1. QRコードにカメラをかざす
アプリを開いて、読み取りたいQRコードにカメラを向けるだけ。リンクの注意点を端末内でチェックします。

2. 注意が出たら、開かずに戻れる
注意や危険の可能性が表示されたら、内容を確認して開くのをやめられます。迷ったときに、いったん立ち止まれます。

3. 読み取ったリンクを、あとから見返す
履歴はこの端末に最大50件残ります。読み取り回数や開封を許可した回数、直近の判定がわかります。履歴から開くときも、もう一度チェックします。不要な履歴は1件ずつでも、まとめてでも削除できます。

チェックの厳しさは「弱・標準・強」から選べます。初期設定では、警告がないリンクは自動で開きます。設定から、すべてのリンクを開く前に行き先を確認することもできます。外部チェックをONにしていてチェックが完了しなかった場合は、開く前に確認画面が出ます。

判定は安全性を保証しません。危険なサイトの見逃しや、安全なサイトへの誤警告が起こる可能性があります。リンク先や入力情報を確認してください。

通信とプライバシー
外部チェックは既定OFFです。ONにすると、Google Safe BrowsingへURL候補のSHA-256先頭4バイトを送り、端末内で完全ハッシュを比較します。URL全文はGoogleへ送りませんが、IP等の通信情報が届き、ハッシュの一部から候補が推測される可能性があります。

ブラウザーで開くと対象サイトに接続します。注意・危険・外部未確認の場合、開くかどうかを選ぶまでは接続しません。サイト名の取得は初期設定でオフです。オンにすると、開封を許可した警告のないHTTPSのトップページに限り、履歴用にもう一度アクセスします。

読み取り後の判定や警告への回答などの件数はこの端末で集計します。設定から確認・リセットでき、利用状況を開発者へ送信しません。

iOS/iPadOS18.5以降に対応。現在のアプリ画面は日本語です。

## English

Unsure whether to open a QR-code link?
SafeQR is a QR-code reader that alerts you before opening a link when it finds something to watch out for.

1. Point your camera at a QR code
Open the app and point your camera at the code you want to scan. SafeQR checks the link for potential risks on your device.

2. If a warning appears, you can go back without opening
When a caution or possible danger is shown, you can read the warning and cancel. Take a moment to pause when you are unsure.

3. Find scanned links again
Keep up to 50 history records on your device. See scan counts, opening approvals and the latest check status, and delete records individually or all at once. Links opened from history are checked again.

Choose low, standard, or high strictness. By default, links with no warning open automatically. You can turn on confirmation for every link, including links from history. If external checks are enabled but cannot be completed, a confirmation screen appears before opening.

Risk checks do not guarantee safety. Risky sites may be missed and harmless sites may be flagged. Check the destination and the information you enter.

Network use
External checks are off by default. When enabled, SafeQR sends 4-byte SHA-256 prefixes of URL candidates to Google Safe Browsing and compares full hashes on your device. The raw URL is not sent to Google, but network information such as your IP address is visible and prefixes may allow candidates to be inferred.

Opening a link contacts its destination. If you see a warning or an unverified result, SafeQR waits for your approval. Site title lookup is off by default. Turning it on adds a separate request only for an approved HTTPS home page with no warning.

Review and reset local usage counts in Settings. SafeQR keeps these counts on your device and does not send them to the developer.

Requires iOS/iPadOS18.5 or later. The app interface is currently in Japanese.

## 審査用の添付ファイル

[qr-caution.png](app-review/qr-caution.png) を App Review の添付欄に指定する。これは掲載画像6枚とは別の動作確認用。

## 審査メモ

ログインは不要です。カメラ権限を許可し、HTTP(S)のURLを含むQRコードを読み取ってください。画像や動画は保存しません。
通常のURLは警告がなければ自動で開きます。「設定」から「すべてのリンクを開く前に確認する」をオンにすると、履歴からの再訪でも、開く前に行き先が表示されます。
注意の表示を試すには、添付の qr-caution.png を別の画面に表示してください。初期設定（標準、外部チェックはオフ）のまま読み取ると、https://paypal.example.invalid に対する注意が出ます。予約済みのテスト用ドメインです。「やめる（推奨）」を選ぶと、リンク先に接続せず履歴に判定が残ります。
Google Safe Browsingは初期設定でオフです。オンにした場合、端末でURL候補から計算したSHA-256の先頭4バイトを照会し、完全なハッシュの比較は端末内で行います。外部チェックが完了しなければ開封確認を表示します。サイト名取得も初期設定でオフです。設定で有効にした場合のみ、警告のないHTTPSトップページの開封許可後に補助リクエストを行い、転送を拒否します。
端末内の利用状況は設定からリセットできます。履歴は最大50件で個別・一括削除できます。プライバシーポリシー、Apple標準使用許諾契約、お問い合わせ先は設定の「アプリ情報」にあります。
