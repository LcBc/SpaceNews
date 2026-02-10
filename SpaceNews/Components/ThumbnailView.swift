//
//  ThumbnailView.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import UIKit

final class ThumbnailView: UIView {

    private static let placeholderEmojis = ["🚀", "🛸", "🌙", "⭐", "🌍", "🛰️", "🌟", "☄️", "🪐", "🌌", "🧑‍🚀"]

    var url: String? {
        didSet {
            loadImage()
        }
    }

    enum LocalConstants {
        static let cornerRadius: CGFloat = 8
        enum Placeholder {
            static let widthMultiplier: CGFloat = 0.9
            static let heightMultiplier: CGFloat = 0.9
            static let fontMinSize: CGFloat = 16
            static let fontSizeMultiplier: CGFloat = 0.6
            static let minimumScaleFactor: CGFloat = 0.5
        }
    }

    fileprivate let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = SpaceTheme.cellBackground
        return imageView
    }()

    fileprivate let placeholderLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = LocalConstants.Placeholder.minimumScaleFactor
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        showPlaceholder()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        backgroundColor = SpaceTheme.cellBackground
        layer.cornerRadius = LocalConstants.cornerRadius
        clipsToBounds = true
        addSubview(imageView)
        addSubview(placeholderLabel)

        imageView.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false

        imageView.layer.cornerRadius = LocalConstants.cornerRadius
        imageView.clipsToBounds = true

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            placeholderLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            placeholderLabel.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, multiplier: LocalConstants.Placeholder.widthMultiplier),
            placeholderLabel.heightAnchor.constraint(lessThanOrEqualTo: heightAnchor, multiplier: LocalConstants.Placeholder.heightMultiplier)
        ])

        updatePlaceholderFont()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updatePlaceholderFont()
    }

    private func updatePlaceholderFont() {
        let size = max(
            LocalConstants.Placeholder.fontMinSize,
            min(bounds.width, bounds.height) * LocalConstants.Placeholder.fontSizeMultiplier
        )
        placeholderLabel.font = .systemFont(
            ofSize: size,
            weight: .regular
        )
    }

    private func showPlaceholder() {
        placeholderLabel.text = Self.placeholderEmojis.randomElement()
        placeholderLabel.isHidden = false
        imageView.image = nil
        imageView.isHidden = true
    }

    func reset() {
        url = nil
        showPlaceholder()
    }

    private func loadImage() {
        showPlaceholder()

        guard
            let url = URL(string: url ?? "")
        else {
            return
        }

        Task { [weak self] in
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let image = UIImage(data: data) {
                    await MainActor.run {
                        guard
                            self?.url == url.absoluteString
                        else {
                            return
                        }
                        self?.imageView.image = image
                        self?.placeholderLabel.isHidden = true
                        self?.imageView.isHidden = false
                    }
                }
            } catch {
                #if DEBUG
                print("[ThumbnailView] Failed to load image: \(error)")
                #endif
            }
        }
    }
}

#if DEBUG
extension TestableNamespace where Base: ThumbnailView {
    var placeholderLabel: UILabel { base.placeholderLabel }
    var imageView: UIImageView { base.imageView }
}
#endif
