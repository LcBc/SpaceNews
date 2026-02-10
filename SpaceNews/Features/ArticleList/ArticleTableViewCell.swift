//
//  ArticleTableViewCell.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import UIKit

final class ArticleTableViewCell: UITableViewCell {

    static let reuseIdentifier = String(describing: ArticleTableViewCell.self)

    enum LocalConstants {
        enum Container {
            static let cornerRadius: CGFloat = 12
            static let horizontalInset: CGFloat = 16
            static let verticalInset: CGFloat = 6
        }

        enum Thumbnail {
            static let leading: CGFloat = 16
            static let width: CGFloat = 40
            static let height: CGFloat = 40
        }

        enum Content {
            static let topPadding: CGFloat = 12
            static let leadingPadding: CGFloat = 12
            static let trailingPadding: CGFloat = 16
            static let bottomPadding: CGFloat = 12
        }

        enum Spacing {
            static let titleToSite: CGFloat = 4
            static let siteToAuthor: CGFloat = 2
            static let authorToDate: CGFloat = 2
        }
    }

    fileprivate let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = SpaceTheme.cellBackground
        view.layer.cornerRadius = LocalConstants.Container.cornerRadius
        view.layer.borderWidth = 1
        view.layer.borderColor = SpaceTheme.cellBorder.cgColor
        view.clipsToBounds = true
        return view
    }()

    fileprivate let thumbnailView = ThumbnailView()

    fileprivate let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 16,
            weight: .semibold
        )
        label.numberOfLines = 0
        label.textColor = SpaceTheme.titleText
        return label
    }()

    fileprivate let siteLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 12,
            weight: .medium
        )
        label.textColor = SpaceTheme.secondaryText
        return label
    }()

    fileprivate let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 12,
            weight: .regular
        )
        label.textColor = SpaceTheme.tertiaryText
        return label
    }()

    fileprivate let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 12,
            weight: .regular
        )
        label.textColor = SpaceTheme.tertiaryText
        return label
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(
            style: style,
            reuseIdentifier: reuseIdentifier
        )
        selectionStyle = .none
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        thumbnailView.reset()
    }

    private func setupView() {
        backgroundColor = SpaceTheme.background
        contentView.backgroundColor = SpaceTheme.background
        contentView.addSubview(containerView)
        containerView.addSubview(thumbnailView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(siteLabel)
        containerView.addSubview(authorLabel)
        containerView.addSubview(dateLabel)

        containerView.translatesAutoresizingMaskIntoConstraints = false
        thumbnailView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        siteLabel.translatesAutoresizingMaskIntoConstraints = false
        authorLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: LocalConstants.Container.verticalInset),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: LocalConstants.Container.horizontalInset),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -LocalConstants.Container.horizontalInset),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -LocalConstants.Container.verticalInset),
            thumbnailView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: LocalConstants.Thumbnail.leading),
            thumbnailView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            thumbnailView.widthAnchor.constraint(equalToConstant: LocalConstants.Thumbnail.width),
            thumbnailView.heightAnchor.constraint(equalToConstant: LocalConstants.Thumbnail.height),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: LocalConstants.Content.topPadding),
            titleLabel.leadingAnchor.constraint(equalTo: thumbnailView.trailingAnchor, constant: LocalConstants.Content.leadingPadding),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -LocalConstants.Content.trailingPadding),
            siteLabel.topAnchor.constraint(greaterThanOrEqualTo: titleLabel.bottomAnchor, constant: LocalConstants.Spacing.titleToSite),
            siteLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            authorLabel.topAnchor.constraint(greaterThanOrEqualTo: siteLabel.bottomAnchor, constant: LocalConstants.Spacing.siteToAuthor),
            authorLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            dateLabel.topAnchor.constraint(greaterThanOrEqualTo: authorLabel.bottomAnchor, constant: LocalConstants.Spacing.authorToDate),
            dateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            dateLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -LocalConstants.Content.bottomPadding)
        ])
    }

    func configure(with article: Article) {
        titleLabel.text = article.title
        siteLabel.text = article.newsSite
        authorLabel.text = article.authors.first?.name ?? "—"
        dateLabel.text = DateFormatHelper.formatDate(article.updatedAt)
        thumbnailView.url = article.imageUrl
    }

}

#if DEBUG
extension TestableNamespace where Base: ArticleTableViewCell {

    var titleLabel: UILabel {
        base.titleLabel
    }

    var siteLabel: UILabel {
        base.siteLabel
    }

    var authorLabel: UILabel {
        base.authorLabel
    }

    var dateLabel: UILabel {
        base.dateLabel
    }

    var thumbnailView: ThumbnailView {
        base.thumbnailView
    }
}
#endif
