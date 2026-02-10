//
//  InfoView.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import UIKit




final class InfoView: UIView {

    struct ViewData {
        struct Action {
            let label: String
            let handler: () -> Void
        }
        let icon: String
        let title: String
        let action: Action?
    }

    enum LocalConstants {
        static let emojiFontSize: CGFloat = 80
        static let textFontSize: CGFloat = 18
        static let emojiToTextSpacing: CGFloat = 16
        static let emojiCenterYOffset: CGFloat = -30
        static let messageToButtonSpacing: CGFloat = 24
        static let buttonHeight: CGFloat = 44
        static let buttonCornerRadius: CGFloat = 10
        static let buttonBorderWidth: CGFloat = 1.5
        static let buttonHorizontalPadding: CGFloat = 24
    }

    var viewData: ViewData? {
        didSet {
            applyViewData()
        }
    }

    private func applyViewData() {
        emojiLabel.text = viewData?.icon
        messageLabel.text = viewData?.title
        actionButton.isHidden = viewData?.action == nil
        actionButton.setTitle(viewData?.action?.label, for: .normal)
        isUserInteractionEnabled = viewData?.action != nil
    }

    fileprivate let emojiLabel: UILabel = {
        let label = UILabel()
        label.text = "🚀"
        label.font = .systemFont(
            ofSize: LocalConstants.emojiFontSize,
            weight: .regular
        )
        label.textAlignment = .center
        return label
    }()

    fileprivate let messageLabel: UILabel = {
        let label = UILabel()
        label.text = "Launching results..."
        label.font = .systemFont(
            ofSize: LocalConstants.textFontSize,
            weight: .medium
        )
        label.textColor = SpaceTheme.secondaryText
        label.textAlignment = .center
        return label
    }()

    fileprivate lazy var actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitleColor(SpaceTheme.titleText, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.backgroundColor = SpaceTheme.cellBackground
        button.layer.cornerRadius = LocalConstants.buttonCornerRadius
        button.layer.borderWidth = LocalConstants.buttonBorderWidth
        button.layer.borderColor = SpaceTheme.cellBorder.cgColor
        button.addTarget(self, action: #selector(actionButtonTapped), for: .touchUpInside)
        button.isHidden = true
        return button
    }()

    override init(frame: CGRect) {
        super.init(
            frame: frame
        )
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        backgroundColor = SpaceTheme.background
        isUserInteractionEnabled = true

        addSubview(emojiLabel)
        addSubview(messageLabel)
        addSubview(actionButton)

        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        actionButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            emojiLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: LocalConstants.emojiCenterYOffset),
            messageLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: LocalConstants.emojiToTextSpacing),
            messageLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            actionButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: LocalConstants.messageToButtonSpacing),
            actionButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            actionButton.heightAnchor.constraint(equalToConstant: LocalConstants.buttonHeight),
            actionButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 100)
        ])
    }

    @objc private func actionButtonTapped() {
        viewData?.action?.handler()
    }
}

#if DEBUG
extension TestableNamespace where Base: InfoView {
    var emojiLabel: UILabel { base.emojiLabel }
    var messageLabel: UILabel { base.messageLabel }
    var actionButton: UIButton { base.actionButton }
}
#endif
