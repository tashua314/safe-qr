import UIKit

class SwitchTableViewCell: UITableViewCell {
    // MARK: - UI Components

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let switchControl = UISwitch()

    // MARK: - Properties

    /// スイッチ変更時のコールバック
    private var onSwitchChanged: ((Bool) -> Void)?

    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI Setup

    private func setupUI() {
        selectionStyle = .none

        setupTitleLabel()
        setupSubtitleLabel()
        setupSwitchControl()
        setupConstraints()
    }

    private func setupTitleLabel() {
        titleLabel.font = .preferredFont(forTextStyle: .body)
        titleLabel.numberOfLines = 0
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.adjustsFontForContentSizeCategory = true
        contentView.addSubview(titleLabel)
    }

    private func setupSubtitleLabel() {
        subtitleLabel.font = .preferredFont(forTextStyle: .footnote)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.adjustsFontForContentSizeCategory = true
        contentView.addSubview(subtitleLabel)
    }

    private func setupSwitchControl() {
        switchControl.translatesAutoresizingMaskIntoConstraints = false
        switchControl.addTarget(self, action: #selector(switchValueChanged), for: .valueChanged)
        contentView.addSubview(switchControl)
    }

    private func setupConstraints() {
        let normal = [
            titleLabel.trailingAnchor.constraint(equalTo: switchControl.leadingAnchor, constant: -16),
            switchControl.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4)
        ]
        let expanded = [
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            switchControl.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.topAnchor.constraint(equalTo: switchControl.bottomAnchor, constant: 8)
        ]
        switchControl.setContentCompressionResistancePriority(.required, for: .horizontal)
        switchControl.setContentHuggingPriority(.required, for: .horizontal)
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 34),
            switchControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
        let large = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
        NSLayoutConstraint.activate(large ? expanded : normal)
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (cell: SwitchTableViewCell, _: UITraitCollection) in
            let large = cell.traitCollection.preferredContentSizeCategory.isAccessibilityCategory
            NSLayoutConstraint.deactivate(large ? normal : expanded)
            NSLayoutConstraint.activate(large ? expanded : normal)
        }
    }

    // MARK: - Configuration

    /**
     * セルの設定
     * @param title: メインタイトル
     * @param subtitle: サブタイトル
     * @param isOn: スイッチの初期状態
     * @param onSwitchChanged: スイッチ変更時のコールバック
     */
    func configure(title: String, subtitle: String?, isOn: Bool, onSwitchChanged: @escaping (Bool) -> Void) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        subtitleLabel.isHidden = subtitle == nil
        switchControl.accessibilityLabel = title
        switchControl.accessibilityHint = subtitle
        switchControl.isOn = isOn
        self.onSwitchChanged = onSwitchChanged
    }

    // MARK: - Actions

    @objc private func switchValueChanged() {
        onSwitchChanged?(switchControl.isOn)
    }
}

// MARK: - SegmentedTableViewCell

/*
 * セグメンテッドコントロール付きテーブルビューセル
 * 複数選択肢から1つを選ぶ設定項目用
 */
