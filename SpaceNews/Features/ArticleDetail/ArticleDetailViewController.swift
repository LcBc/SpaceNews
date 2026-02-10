//
//  ArticleDetailViewController.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import SafariServices
import UIKit

@MainActor
final class ArticleDetailViewController: UIViewController {

    enum LocalConstants {
        static let heroAspectRatio: CGFloat = 9 / 16
        static let heroMaxHeightFraction: CGFloat = 0.45
        static let horizontalPadding: CGFloat = 20
        static let stackSpacing: CGFloat = 16
        static let buttonHeight: CGFloat = 50
    }

    private let viewModel: ArticleDetailViewModelProtocol

    fileprivate let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.showsVerticalScrollIndicator = false
        scroll.alwaysBounceVertical = true
        return scroll
    }()

    fileprivate let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = LocalConstants.stackSpacing
        stack.alignment = .fill
        return stack
    }()

    fileprivate let heroImageView = ThumbnailView()

    fileprivate let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 22,
            weight: .bold
        )
        label.textColor = SpaceTheme.titleText
        label.numberOfLines = 0
        return label
    }()

    fileprivate let metaLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 14,
            weight: .regular
        )
        label.textColor = SpaceTheme.tertiaryText
        label.numberOfLines = 0
        return label
    }()

    fileprivate let summaryLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 16,
            weight: .regular
        )
        label.textColor = SpaceTheme.secondaryText
        label.numberOfLines = 0
        return label
    }()

    fileprivate let readMoreButton: UIButton = {
        let button = UIButton(
            type: .system
        )
        button.setTitle(
            "Read in browser",
            for: .normal
        )
        button.titleLabel?.font = .systemFont(
            ofSize: 16,
            weight: .semibold
        )
        button.backgroundColor = SpaceTheme.cellBorder
        button.setTitleColor(
            .white,
            for: .normal
        )
        button.layer.cornerRadius = 12
        button.clipsToBounds = true
        return button
    }()

    fileprivate var safariViewController: SFSafariViewController?

    init(viewModel: ArticleDetailViewModelProtocol) {
        self.viewModel = viewModel
        super.init(
            nibName: nil,
            bundle: nil
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        configureContent()
    }

    private func setupView() {
        view.backgroundColor = SpaceTheme.background
        title = "Article"

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        contentStack.addArrangedSubview(heroImageView)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(metaLabel)
        contentStack.addArrangedSubview(summaryLabel)
        contentStack.addArrangedSubview(readMoreButton)

        readMoreButton.addTarget(
            self,
            action: #selector(openArticleURL),
            for: .touchUpInside
        )

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        heroImageView.translatesAutoresizingMaskIntoConstraints = false

        let heroAspectConstraint = heroImageView.heightAnchor.constraint(equalTo: heroImageView.widthAnchor, multiplier: LocalConstants.heroAspectRatio)
        heroAspectConstraint.priority = .defaultHigh

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: LocalConstants.horizontalPadding),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -LocalConstants.horizontalPadding),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -LocalConstants.horizontalPadding * 2),
            heroAspectConstraint,
            heroImageView.heightAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.heightAnchor, multiplier: LocalConstants.heroMaxHeightFraction),
            readMoreButton.heightAnchor.constraint(equalToConstant: LocalConstants.buttonHeight)
        ])
    }

    private func configureContent() {
        let article = viewModel.article
        titleLabel.text = article.title
        summaryLabel.text = article.summary.isEmpty ? "" : article.summary
        heroImageView.url = article.imageUrl

        let authorNames = article.authors.map(\.name).joined(
            separator: ", "
        )
        let published = DateFormatHelper.formatDate(article.publishedAt)
        let updated = DateFormatHelper.formatDate(article.updatedAt)
        metaLabel.text = [
            article.newsSite,
            authorNames.isEmpty ? nil : authorNames,
            "Published: \(published)",
            "Updated: \(updated)"
        ]
        .compactMap { $0 }
        .filter { !$0.isEmpty }
        .joined(separator: " · ")
    }

    @objc private func openArticleURL() {
        guard
            let url = URL(
                string: viewModel.article.url
            )
        else {
            return
        }

        let safari = SFSafariViewController(
            url: url
        )

        safari.delegate = self

        safariViewController = safari

        present(safari, animated: true )
    }
}

extension ArticleDetailViewController: @preconcurrency SFSafariViewControllerDelegate {

    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        safariViewController = nil
    }
}

#if DEBUG
extension TestableNamespace where Base: ArticleDetailViewController {
    var scrollView: UIScrollView {
        base.scrollView
    }

    var contentStack: UIStackView {
        base.contentStack
    }

    var heroImageView: ThumbnailView {
        base.heroImageView
    }

    var titleLabel: UILabel {
        base.titleLabel
    }

    var metaLabel: UILabel {
        base.metaLabel
    }

    var summaryLabel: UILabel {
        base.summaryLabel
    }

    var readMoreButton: UIButton {
        base.readMoreButton
    }

    @MainActor
    var safariViewController: SFSafariViewController? {
        base.safariViewController
    }
}
#endif
