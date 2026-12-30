import SafariServices
import UIKit

final class SettingsViewController: UITableViewController {
    private enum Row {
        case strictness, advisory, external, confirmation, titles, storage, usage, version, about
        case link(String, String)
    }

    private let sections: [(String, [Row])] = [
        ("安全確認", [.strictness, .advisory, .external, .confirmation]),
        ("履歴と利用状況", [.storage, .titles, .usage]),
        ("アプリ情報", [
            .about, .link("プライバシーポリシー", "https://techguide.jp/safeqr/privacy/"),
            .link("利用規約（Apple標準使用許諾契約）", "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"),
            .link("お問い合わせ", "https://techguide.jp/contact/?category=other&subject=SafeQR"), .version
        ])
    ]
    private let settings = SettingsStore.shared

    init() {
        super.init(style: .insetGrouped)
    }

    required init?(coder _: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "設定"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "閉じる", style: .plain, target: self, action: #selector(close))
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 90
    }

    @objc private func close() {
        dismiss(animated: true)
    }

    override func numberOfSections(in _: UITableView) -> Int {
        sections.count
    }

    override func tableView(_: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].0
    }

    override func tableView(_: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].1.count
    }

    override func tableView(_: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch sections[indexPath.section].1[indexPath.row] {
        case .strictness:
            let cell = SegmentedTableViewCell(style: .default, reuseIdentifier: nil)
            let levels = SafetyStrictness.allCases
            cell.configure(
                title: "安全確認の厳しさ", options: levels.map(\.displayName),
                selectedIndex: levels.firstIndex(of: settings.safetyStrictness) ?? 1
            ) { [weak self] index in
                if levels.indices.contains(index) { self?.settings.safetyStrictness = levels[index] }
            }
            return cell
        case .advisory:
            return advisoryCell()
        case .external:
            return toggle("外部安全性チェック", "Googleに危険なサイトとして報告されていないか調べます。", \.isExternalReputationEnabled)
        case .confirmation:
            return toggle("すべてのリンクを開く前に確認する", "履歴から開くときも確認します。オフでも警告があれば確認します。", \.confirmEveryLink)
        case .storage:
            return info("履歴の保存", "開かなかったURLも含め、この端末に最大50件保存します。履歴の「編集」から削除できます。")
        case .titles:
            return toggle(
                "サイト名を取得する", "開封許可後、警告のないHTTPSのトップページに限り、履歴用にもう一度アクセスします。",
                \.fetchHomepageTitles
            )
        case .usage:
            return info("この端末の利用状況", "集計の確認とリセット", action: true)
        case let .link(title, _):
            return info(title, nil, action: true)
        case .version:
            let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
            let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
            return info("バージョン", "\(version)（\(build)）")
        case .about:
            return info("SafeQRについて", "QRコードを読み取って、開く前に行き先の危険に気づけるようお手伝いします。\n提供　TechGuide合同会社")
        }
    }

    private func info(_ title: String, _ detail: String?, action: Bool = false) -> UITableViewCell {
        let cell = UITableViewCell()
        var content = cell.defaultContentConfiguration()
        content.text = title
        content.secondaryText = detail
        content.textProperties.numberOfLines = 0
        content.secondaryTextProperties.numberOfLines = 0
        content.secondaryTextProperties.color = .secondaryLabel
        cell.contentConfiguration = content
        cell.accessoryType = action ? .disclosureIndicator : .none
        cell.selectionStyle = action ? .default : .none
        if action { cell.accessibilityTraits.insert(.button) }
        return cell
    }

    private func toggle(_ name: String, _ detail: String, _ path: ReferenceWritableKeyPath<SettingsStore, Bool>) -> UITableViewCell {
        let cell = SwitchTableViewCell(style: .default, reuseIdentifier: nil)
        cell.configure(title: name, subtitle: detail, isOn: settings[keyPath: path]) { [weak self] enabled in
            self?.settings[keyPath: path] = enabled
        }
        return cell
    }

    private func advisoryCell() -> UITableViewCell {
        let cell = UITableViewCell()
        cell.selectionStyle = .none
        let notice = GoogleSafetyAdvisoryView()
        notice.configureIntroduction()
        cell.contentView.addSubview(notice)
        let margins = cell.contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            notice.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            notice.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            notice.topAnchor.constraint(equalTo: margins.topAnchor),
            notice.bottomAnchor.constraint(equalTo: margins.bottomAnchor)
        ])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch sections[indexPath.section].1[indexPath.row] {
        case let .link(_, address):
            if let url = URL(string: address) { present(SFSafariViewController(url: url), animated: true) }
        case .usage:
            navigationController?.pushViewController(UsageViewController(style: .insetGrouped), animated: true)
        default: break
        }
    }
}

private final class UsageViewController: UITableViewController {
    private let metrics = UsageMetrics.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "この端末の利用状況"
    }

    override func numberOfSections(in _: UITableView) -> Int {
        2
    }

    override func tableView(_: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? metrics.summary.count : 1
    }

    override func tableView(_: UITableView, titleForFooterInSection section: Int) -> String? {
        if section == 1 { return "集計を消しても、履歴と設定は変わりません。" }
        return "この端末での集計開始またはリセット以降の件数です。利用状況は送信しません。\n"
            + "判定完了は読み取った有効なURLが対象です。警告への回答と外部チェックには履歴からの再確認も含みます。外部結果の再利用は成功率から除きます。"
    }

    override func tableView(_: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        var content = cell.defaultContentConfiguration()
        if indexPath.section == 0 {
            let (name, value) = metrics.summary[indexPath.row]
            content.text = name
            content.secondaryText = value
            cell.selectionStyle = .none
        } else {
            content.text = "集計をリセット"
            content.textProperties.color = .systemRed
            cell.accessibilityTraits.insert(.button)
        }
        cell.contentConfiguration = content
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.section == 1 else { return }
        let alert = UIAlertController(title: "集計をリセットしますか？", message: "履歴と設定はそのまま残ります。", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "キャンセル", style: .cancel))
        alert.addAction(UIAlertAction(title: "リセット", style: .destructive) { [weak self] _ in
            self?.metrics.reset()
            self?.tableView.reloadData()
        })
        present(alert, animated: true)
    }
}
