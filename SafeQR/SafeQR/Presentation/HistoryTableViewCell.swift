import UIKit

final class HistoryTableViewCell: UITableViewCell {
    private let domain = UILabel()
    private let pageTitle = UILabel()
    private let status = UILabel()
    private let date = UILabel()
    private let counts = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        let stack = UIStackView(arrangedSubviews: [domain, pageTitle, status, date, counts])
        stack.axis = .vertical
        stack.spacing = 5
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)
        let margins = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: margins.topAnchor, constant: 4),
            stack.bottomAnchor.constraint(equalTo: margins.bottomAnchor, constant: -4),
            stack.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: margins.trailingAnchor)
        ])
        for label in [domain, pageTitle, status, date, counts] {
            label.adjustsFontForContentSizeCategory = true
            label.numberOfLines = 0
            label.font = .preferredFont(forTextStyle: .subheadline)
            label.textColor = .secondaryLabel
        }
        domain.font = .preferredFont(forTextStyle: .headline)
        domain.textColor = .label
        domain.lineBreakMode = .byCharWrapping
        status.font = .preferredFont(forTextStyle: .body)
        accessoryType = .disclosureIndicator
    }

    required init?(coder _: NSCoder) {
        nil
    }

    func configure(with record: ScanRecord) {
        let host = ScanRecord.extractDomain(from: record.url)
        domain.text = host
        pageTitle.text = record.displayTitle
        pageTitle.isHidden = record.displayTitle.caseInsensitiveCompare(host) == .orderedSame
        status.text = record.safetyDisplayText
        switch record.safety {
        case .danger: status.textColor = .systemRed
        case .caution: status.textColor = .systemBrown
        case .safe: status.textColor = record.verification == .unverified ? .systemBrown : .label
        }
        date.text = record.scannedAt.formatted(.dateTime.locale(Locale(identifier: "ja_JP")).year().month().day().hour().minute())
        let prefix = record.legacyCount > 0 ? "更新後 " : ""
        counts.text = "\(prefix)読み取り \(record.scanCount)回 · 開封許可 \(record.openCount)回"
        counts.isHidden = record.scanCount == 0 && record.openCount == 0
    }
}
