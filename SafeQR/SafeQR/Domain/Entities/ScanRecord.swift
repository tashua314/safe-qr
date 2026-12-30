import Foundation

/**
 * スキャン履歴のドメインエンティティ
 * Core DataのScanRecordEntityとは分離して、ドメイン層で扱うモデル
 */
struct ScanRecord {
    // MARK: - プロパティ

    /// 一意識別子
    let id: UUID

    /// スキャンしたURL
    let url: String

    /// ページタイトル（後から取得するため Optional）
    var title: String?

    /// 旧モデルと互換性のあるドメインの補助値。履歴にはURL自体も保存する。
    let domainHash: String

    /// 安全性レベル（0: safe, 1: caution, 2: danger）
    let safety: SafetyLevel

    /// 最後にスキャンした日時
    let scannedAt: Date

    // 旧版のvisitCountには再訪とキャンセルが混在する。内訳の推定には使わない。
    var legacyCount: Int32 = 0
    var scanCount: Int32 = 0
    var openCount: Int32 = 0
    var verification: Verification = .unknown
    var favicon: Data?

    enum Verification: String {
        case unknown, local, checked, cached, unverified

        var label: String {
            switch self {
            case .unknown: return "確認状況不明"
            case .local: return "端末内のみ"
            case .checked: return "外部確認済み"
            case .cached: return "外部結果を再利用"
            case .unverified: return "外部未確認"
            }
        }
    }

    init(url: String, safety: SafetyLevel, domainHash: String, id: UUID = UUID(), scannedAt: Date = Date()) {
        self.id = id
        self.url = url
        self.domainHash = domainHash
        self.safety = safety
        self.scannedAt = scannedAt
    }

    // MARK: - ヘルパーメソッド

    /**
     * URLからドメイン部分を抽出
     * @param url: 対象URL
     * @return: ドメイン文字列（取得失敗時はURL全体）
     */
    static func extractDomain(from url: String) -> String {
        guard let urlObject = URL(string: url),
              let host = urlObject.host else {
            return url // ドメイン抽出失敗時はURL全体を返す
        }
        return host
    }

    static func generateDomainHash(from url: String) -> String {
        String(extractDomain(from: url).hashValue)
    }

    var displayTitle: String {
        let domain = Self.extractDomain(from: url)
        guard let title, !title.isEmpty, title != url else { return domain }
        return title
    }

    var safetyDisplayText: String {
        if safety == .safe && (verification == .unknown || verification == .unverified) {
            return verification.label
        }
        return "\(safety == .safe ? "警告なし" : safety.displayName) · \(verification.label)"
    }
}
