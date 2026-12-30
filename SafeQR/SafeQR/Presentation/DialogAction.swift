import UIKit

extension UIButton {
    func configureDialogAction(_ style: Configuration) {
        let currentTitle = title(for: .normal)
        var config = style
        config.title = currentTitle
        config.cornerStyle = .medium
        config.contentInsets = .init(top: 12, leading: 10, bottom: 12, trailing: 10)
        config.titleLineBreakMode = .byCharWrapping
        config.titleAlignment = .center
        configuration = config
        titleLabel?.numberOfLines = 0
        titleLabel?.textAlignment = .center
        titleLabel?.adjustsFontForContentSizeCategory = true
        setContentCompressionResistancePriority(.required, for: .vertical)
    }
}
