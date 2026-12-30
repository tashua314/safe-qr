# 現在の内部インターフェース

2026-12-30時点。外部向け公開APIではなく、アプリ内部のSwift型と責務を示す。型定義の正本はソースに置く。

| 責務 | 実装・契約 | 主な動作 |
|---|---|---|
| カメラ | `QRScannerServiceProtocol` / `QRScannerService` | `scanResult: AnyPublisher<String, Never>`、権限要求、開始/停止、トーチ、プレビュー。SimulatorはDebugのテスト用URLボタンを使う |
| QR内容の検証 | `QRCodeProcessorProtocol` / `QRCodeProcessor` | URL形式とスキームを検証し、許可しない入力を拒否する |
| ローカル判定 | `UrlRiskEvaluator` | URL文字列と厳しさから`SafetyLevel`を返す。safeは安全の保証ではない |
| 完全評価 | `URLEvaluationServiceProtocol` / `EnhancedUrlRiskEvaluator` | `evaluateComplete(url:completion:)`で外部照会を待つ。外部失敗/未知はfallbackとして保持 |
| Google照会 | `SafeBrowsingAPIClientProtocol` | `checkURL`はResult、`checkURLs`はURLごとのResultを返す。失敗をsafeへ置き換えない |
| 開封の状態管理 | `ScannerViewModel` | ready → processing → requiresConfirmationまたはopening。同じ判定への承認は一度だけ消費し、古い完了通知を無視する |
| タイトル | `HtmlTitleFetcherProtocol` | `fetchTitle(from:completion:)`。設定オンかつ開封を許可した警告なしのHTTPSトップページだけに通信し、タイトル取得のリダイレクトには追従しない |
| 履歴 | `HistoryRepositoryProtocol` / `HistoryRepository` | `saveEvaluation` で判定と確認経路を保存し、`recordOpening` で開封許可を数える。Core DataのScanRecordEntityは最新50件まで。失敗時はthrow |
| 設定 | `SettingsStore` | 厳しさ・外部チェック・毎回確認・サイト名取得を保存する |

プロトコルの正本は[Common/Protocols.swift](../SafeQR/SafeQR/Common/Protocols.swift)。`ScanRecord`は公開structではなくCore Dataモデルである。

外部送信は[reputation-design.md](reputation-design.md)、通信の同意条件は[scan-consent-design.md](scan-consent-design.md)、ログは[logging-policy.md](logging-policy.md)を参照。
