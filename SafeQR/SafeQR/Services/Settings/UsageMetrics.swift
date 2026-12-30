import Foundation

/// メインキューで更新する端末ごとの合計値。URL・時刻・識別子を引数に取らない。
final class UsageMetrics {
    enum Count: String, CaseIterable {
        case started, completed, accepted, declined, verified, unverified, cached
    }

    static let shared = UsageMetrics()
    // この起動中の初回プレビューだけ。永続化しない。
    var cameraPreviewMilliseconds: Int?
    private let defaults: UserDefaults
    private let key = "safeqr.usage.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    private var counts: [String: Int] {
        get { defaults.dictionary(forKey: key) as? [String: Int] ?? [:] }
        set { defaults.set(newValue, forKey: key) }
    }

    func record(_ count: Count) {
        var values = counts
        values[count.rawValue, default: 0] += 1
        counts = values
    }

    func value(_ count: Count) -> Int {
        counts[count.rawValue] ?? 0
    }

    func reset() {
        defaults.removeObject(forKey: key)
        cameraPreviewMilliseconds = nil
    }

    static func rate(_ count: Int, of total: Int) -> String {
        guard total > 0 else { return "対象なし" }
        let percentage = (Double(count) / Double(total)).formatted(.percent.precision(.fractionLength(0 ... 1)))
        return "\(count) / \(total) 件（\(percentage)）"
    }

    var summary: [(String, String)] {
        let declined = value(.declined)
        let verified = value(.verified)
        return [
            ("読み取り後の判定完了", Self.rate(value(.completed), of: value(.started))),
            ("警告後に開かずに戻った割合", Self.rate(declined, of: declined + value(.accepted))),
            ("外部チェックの成功", Self.rate(verified, of: verified + value(.unverified))),
            ("外部結果の再利用", "\(value(.cached)) 件"),
            ("今回のカメラ準備時間", cameraPreviewMilliseconds.map { "\($0) ms" } ?? "未計測")
        ]
    }
}
