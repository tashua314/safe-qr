import UIKit

/**
 * ScannerViewController専用のUI管理クラス
 * - UIコンポーネントの作成と配置
 * - レイアウト管理
 * - UI状態の更新
 * - ボタンスタイルの統一
 */
class ScannerUIManager: ScannerUIManagerProtocol {
    // MARK: - UI Components

    private(set) var cameraPreviewView = UIView()
    private(set) var guideLabel = UILabel()
    private(set) var scanOverlayView = UIView()
    private(set) var statusLabel = UILabel()
    private(set) var historyButton = UIButton()
    private(set) var settingsButton = UIButton()
    private(set) var lightButton = UIButton()

    // MARK: - Private Properties

    private weak var viewController: UIViewController?
    private var buttonActions: ButtonActions?
    var historyWarning: String? {
        didSet {
            if currentStatus == .ready { updateStatusLabel(for: .ready) }
        }
    }

    private var currentStatus: ScanStatus = .ready
    private var isUIConfigured = false

    // MARK: - Button Actions Container

    private struct ButtonActions {
        let historyAction: () -> Void
        let settingsAction: () -> Void
        let lightAction: () -> Void
    }

    // MARK: - Public Methods

    func setupUI(in viewController: UIViewController) {
        self.viewController = viewController

        createUIComponents()
        isUIConfigured = true
        configureUIComponents()
        setupAutoLayout()
        configureInitialState()
    }

    func updateUI(for status: ScanStatus) {
        DispatchQueue.main.async { [weak self] in
            self?.updateStatusLabel(for: status)
            self?.updateOverlayAppearance(for: status)
            self?.updateButtonStates(for: status)
        }
    }

    func setButtonActions(
        historyAction: @escaping () -> Void,
        settingsAction: @escaping () -> Void,
        lightAction: @escaping () -> Void
    ) {
        buttonActions = ButtonActions(
            historyAction: historyAction,
            settingsAction: settingsAction,
            lightAction: lightAction
        )

        configureButtonActions()
    }

    // MARK: - UI Component Creation

    private func createUIComponents() {
        cameraPreviewView = UIView()
        guideLabel = UILabel()
        scanOverlayView = UIView()
        statusLabel = UILabel()
        historyButton = createOverlayButton(title: "履歴", systemImage: "clock")
        settingsButton = createOverlayButton(title: "設定", systemImage: "gearshape")
        lightButton = createOverlayButton(title: "ライト", systemImage: "flashlight.off.fill")
    }

    private func configureUIComponents() {
        configureCameraPreviewView()
        configureGuideLabel()
        configureScanOverlayView()
        configureStatusLabel()
    }

    // MARK: - Individual Component Configuration

    private func configureCameraPreviewView() {
        cameraPreviewView.backgroundColor = .black
        cameraPreviewView.translatesAutoresizingMaskIntoConstraints = false
    }

    private func configureGuideLabel() {
        guideLabel.text = "QRコードを枠に合わせます"
        guideLabel.font = .preferredFont(forTextStyle: .body)
        guideLabel.adjustsFontForContentSizeCategory = true
        guideLabel.accessibilityIdentifier = "scanner-guide"
        guideLabel.backgroundColor = AppConstants.Colors.overlayBackground
        guideLabel.layer.cornerRadius = 8
        guideLabel.clipsToBounds = true
        guideLabel.textColor = .white
        guideLabel.textAlignment = .center
        guideLabel.numberOfLines = 0
        guideLabel.translatesAutoresizingMaskIntoConstraints = false

        // タッチイベントを通過させる
        guideLabel.isUserInteractionEnabled = false
    }

    private func configureScanOverlayView() {
        scanOverlayView.backgroundColor = .clear
        scanOverlayView.layer.borderColor = UIColor.white.cgColor
        scanOverlayView.layer.borderWidth = 2
        scanOverlayView.layer.cornerRadius = AppConstants.UI.overlayCornerRadius
        scanOverlayView.translatesAutoresizingMaskIntoConstraints = false

        // タッチイベントを通過させる
        scanOverlayView.isUserInteractionEnabled = false

        // スキャンエリアのアニメーション効果を追加
        addScanAnimation()
    }

    private func configureStatusLabel() {
        statusLabel.text = "スキャン準備中..."
        statusLabel.font = .preferredFont(forTextStyle: .footnote)
        statusLabel.adjustsFontForContentSizeCategory = true
        statusLabel.backgroundColor = AppConstants.Colors.overlayBackground
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        // タッチイベントを通過させる
        statusLabel.isUserInteractionEnabled = false
    }

    // MARK: - Button Creation Helper

    private func createOverlayButton(title: String, systemImage: String) -> UIButton {
        let button = UIButton(type: .system)

        // iOS 15+ のUIButtonConfigurationを使用
        button.accessibilityLabel = title
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: systemImage)
        config.imagePadding = 6
        config.contentInsets = .init(top: 8, leading: 12, bottom: 8, trailing: 12)
        config.baseBackgroundColor = AppConstants.Colors.overlayBackground
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        button.configuration = config
        button.configurationUpdateHandler = { control in
            let category = control.traitCollection.preferredContentSizeCategory
            control.configuration?.title = category.isAccessibilityCategory ? nil : title
        }
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        button.widthAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        return button
    }

    private func setupAutoLayout() {
        guard let viewController = viewController, let view = viewController.view else { return }

        // Add all subviews
        view.addSubview(cameraPreviewView)
        view.addSubview(guideLabel)
        view.addSubview(scanOverlayView)
        view.addSubview(statusLabel)
        view.addSubview(historyButton)
        view.addSubview(settingsButton)
        view.addSubview(lightButton)

        // Camera Preview (Full screen)
        let safe = view.safeAreaLayoutGuide
        let side = scanOverlayView.widthAnchor.constraint(equalToConstant: 250)
        side.priority = UILayoutPriority(700)
        let center = scanOverlayView.centerYAnchor.constraint(equalTo: safe.centerYAnchor)
        center.priority = .defaultLow
        NSLayoutConstraint.activate([
            cameraPreviewView.topAnchor.constraint(equalTo: view.topAnchor),
            cameraPreviewView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraPreviewView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cameraPreviewView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            historyButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            historyButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            settingsButton.topAnchor.constraint(equalTo: historyButton.topAnchor),
            settingsButton.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            settingsButton.leadingAnchor.constraint(greaterThanOrEqualTo: historyButton.trailingAnchor, constant: 12),
            guideLabel.topAnchor.constraint(equalTo: historyButton.bottomAnchor, constant: 12),
            guideLabel.topAnchor.constraint(greaterThanOrEqualTo: settingsButton.bottomAnchor, constant: 8),
            guideLabel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            guideLabel.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            scanOverlayView.topAnchor.constraint(greaterThanOrEqualTo: guideLabel.bottomAnchor, constant: 10),
            scanOverlayView.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            scanOverlayView.widthAnchor.constraint(lessThanOrEqualTo: safe.widthAnchor, constant: -32),
            scanOverlayView.heightAnchor.constraint(equalTo: scanOverlayView.widthAnchor),
            side, center,
            statusLabel.topAnchor.constraint(equalTo: scanOverlayView.bottomAnchor, constant: 10),
            statusLabel.leadingAnchor.constraint(equalTo: guideLabel.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: guideLabel.trailingAnchor),
            statusLabel.bottomAnchor.constraint(lessThanOrEqualTo: lightButton.topAnchor, constant: -8),
            lightButton.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -8),
            lightButton.centerXAnchor.constraint(equalTo: safe.centerXAnchor)
        ])
    }

    private func configureButtonActions() {
        guard buttonActions != nil else { return }

        historyButton.addTarget(self, action: #selector(historyButtonTapped), for: .touchUpInside)
        settingsButton.addTarget(self, action: #selector(settingsButtonTapped), for: .touchUpInside)
        lightButton.addTarget(self, action: #selector(lightButtonTapped), for: .touchUpInside)
    }

    @objc private func historyButtonTapped() {
        addButtonTapAnimation(historyButton)
        buttonActions?.historyAction()
    }

    @objc private func settingsButtonTapped() {
        addButtonTapAnimation(settingsButton)
        buttonActions?.settingsAction()
    }

    @objc private func lightButtonTapped() {
        addButtonTapAnimation(lightButton)
        buttonActions?.lightAction()
    }

    // MARK: - UI State Updates

    private func updateStatusLabel(for status: ScanStatus) {
        guard isUIConfigured else {
            return
        }

        currentStatus = status
        switch status {
        case .ready:
            statusLabel.text = historyWarning
            statusLabel.textColor = .white
        case .processing, .opening:
            statusLabel.text = "処理中..."
            statusLabel.textColor = .systemYellow
        case .evaluated:
            statusLabel.text = "判定完了"
            statusLabel.textColor = .white
        case .error:
            statusLabel.text = "エラーが発生しました"
            statusLabel.textColor = .systemRed
        }
    }

    private func updateOverlayAppearance(for status: ScanStatus) {
        guard isUIConfigured else {
            return
        }

        switch status {
        case .ready:
            scanOverlayView.layer.borderColor = UIColor.white.cgColor
        case .processing, .opening:
            scanOverlayView.layer.borderColor = UIColor.systemYellow.cgColor
        case .evaluated:
            scanOverlayView.layer.borderColor = UIColor.white.cgColor
        case .error:
            scanOverlayView.layer.borderColor = UIColor.systemRed.cgColor
        }
    }

    private func updateButtonStates(for status: ScanStatus) {
        guard isUIConfigured else {
            return
        }

        let isEnabled = status == .ready

        historyButton.isEnabled = isEnabled
        settingsButton.isEnabled = isEnabled
        lightButton.isEnabled = isEnabled

        let alpha: CGFloat = isEnabled ? 1.0 : 0.6
        historyButton.alpha = alpha
        settingsButton.alpha = alpha
    }

    func updateLightButtonState(_ isEnabled: Bool) {
        guard isUIConfigured else {
            return
        }

        lightButton.accessibilityValue = isEnabled ? "オン" : "オフ"
        let imageName = isEnabled ? "flashlight.on.fill" : "flashlight.off.fill"

        if #available(iOS 15.0, *) {
            var config = lightButton.configuration
            config?.image = UIImage(systemName: imageName)
            lightButton.configuration = config
        } else {
            lightButton.setImage(UIImage(systemName: imageName), for: .normal)
        }

        lightButton.backgroundColor = isEnabled ?
            AppConstants.Colors.overlayBackground.withAlphaComponent(0.8) :
            AppConstants.Colors.overlayBackground
    }

    // MARK: - Initial State Configuration

    private func configureInitialState() {
        updateUI(for: .ready)
    }

    // MARK: - Animations

    private func addScanAnimation() {
        // スキャンエリアの点滅アニメーション
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = 1.0
        animation.toValue = 0.5
        animation.duration = 1.0
        animation.repeatCount = .infinity
        animation.autoreverses = true

        scanOverlayView.layer.add(animation, forKey: "scanAnimation")
    }

    private func addButtonTapAnimation(_ button: UIButton) {
        UIView.animate(
            withDuration: AppConstants.UI.animationDuration / 2,
            animations: {
                button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            },
            completion: { _ in
                UIView.animate(withDuration: AppConstants.UI.animationDuration / 2) {
                    button.transform = .identity
                }
            }
        )
    }

    // MARK: - Public Accessors for ViewController

    func getCameraPreviewView() -> UIView {
        return cameraPreviewView
    }
}
