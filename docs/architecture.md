# SafeQRの構成

UIKitのスキャナと履歴はScannerViewModelを通じて同じ開封判断を行う。画面更新はCombineで購読する。

1. QRScannerServiceがカメラ権限を確認し、AVCaptureSessionを開始する。QRCodeProcessorでHTTP(S)のURLを検証する。
2. EnhancedUrlRiskEvaluatorが端末内のUrlRiskEvaluatorを実行する。必要な場合だけSafeBrowsingAPIClientの結果を待つ。失敗や未対応情報は未確認にする。
3. 判定完了後、HistoryRepositoryに最新の危険度と確認経路を保存する。履歴を開いた場合も再評価する。履歴の上限は50件。
4. 警告・外部未確認・毎回確認のいずれかならOpenConfirmViewControllerで選択を受ける。許可済みの開封だけをSFSafariViewControllerへ渡す。サイト名取得を有効にしていて、さらに対象条件を満たす場合だけHtmlTitleFetcherを呼ぶ。
5. UsageMetricsは[計測定義](product-metrics.md)に従い数字だけを端末に残す。データの詳細は[履歴の設計](db-design.md)と[開封確認](scan-consent-design.md)に記載する。
