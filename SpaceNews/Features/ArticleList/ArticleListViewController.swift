//
//  ArticleListViewController.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import UIKit

@MainActor
final class ArticleListViewController: UIViewController {

    private let viewModel: ArticleListViewModelProtocol

    private var previousArticleCount = 0

    fileprivate lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchBar.placeholder = "Search articles"
        controller.searchBar.delegate = self
        controller.obscuresBackgroundDuringPresentation = false
        return controller
    }()

    fileprivate let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = SpaceTheme.secondaryText
        indicator.hidesWhenStopped = true
        return indicator
    }()

    fileprivate let emptyStateView: InfoView = {
        let view = InfoView()
        view.isHidden = true
        return view
    }()

    fileprivate let recordCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(
            ofSize: 12,
            weight: .regular
        )
        label.textColor = SpaceTheme.tertiaryText
        label.textAlignment = .center
        return label
    }()

    fileprivate let tableView: UITableView = {
        let table = UITableView(
            frame: .zero,
            style: .plain
        )
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 100
        table.backgroundColor = SpaceTheme.background
        table.separatorColor = SpaceTheme.tertiaryText.withAlphaComponent(0.3)
        return table
    }()

    init(viewModel: ArticleListViewModelProtocol) {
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
        title = "Space News"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
        setupView()
        bindViewModel()
        Task { [weak self] in
            await self?.viewModel.loadArticles()
        }
    }

    private func setupView() {
        view.backgroundColor = SpaceTheme.background
        view.addSubview(tableView)
        view.addSubview(emptyStateView)
        view.addSubview(recordCountLabel)
        view.addSubview(activityIndicator)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        recordCountLabel.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            emptyStateView.topAnchor.constraint(equalTo: view.topAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: recordCountLabel.topAnchor),
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: recordCountLabel.topAnchor),
            recordCountLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            recordCountLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            recordCountLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            recordCountLabel.heightAnchor.constraint(equalToConstant: 32)
        ])

        tableView.register(
            ArticleTableViewCell.self,
            forCellReuseIdentifier: ArticleTableViewCell.reuseIdentifier
        )
        tableView.dataSource = self
        tableView.delegate = self

        configureSearchBarAppearance()
    }

    private func configureSearchBarAppearance() {
        let searchBar = searchController.searchBar
        searchBar.barTintColor = SpaceTheme.background
        searchBar.searchBarStyle = .minimal
        searchBar.tintColor = SpaceTheme.titleText
        searchBar.searchTextField.textColor = SpaceTheme.titleText
        let placeholderText = "Search..."
        searchController.searchBar.searchTextField.attributedPlaceholder = NSAttributedString(
            string: placeholderText,
            attributes: [NSAttributedString.Key.foregroundColor: SpaceTheme.secondaryText]
        )
    }

    private func bindViewModel() {
        viewModel.onUpdate = { [weak self] in
            self?.updateUI()
        }
    }

    private func updateUI() {
        if viewModel.isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }

        emptyStateView.viewData = viewModel.infoMessage
        emptyStateView.isHidden = viewModel.infoMessage == nil

        let count = viewModel.articles.count
        if count > previousArticleCount {
            let indexPaths = (previousArticleCount..<count).map {
                IndexPath(row: $0,section: 0)
            }

            UIView.performWithoutAnimation {
                tableView.insertRows(at: indexPaths,with: .none)
            }
            
        } else if count < previousArticleCount || previousArticleCount == 0 {
            tableView.reloadData()
        }
        previousArticleCount = count

        recordCountLabel.text = "\(count) launch\(count == 1 ? "" : "es") loaded"
    }
}

// MARK: - UISearchBarDelegate

extension ArticleListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.search(query: searchText)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        viewModel.search(query: searchBar.text)
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        viewModel.search(query: nil)
    }
}

// MARK: - UITableViewDelegate

extension ArticleListViewController: UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        willDisplay cell: UITableViewCell,
        forRowAt indexPath: IndexPath
    ) {
        let threshold = viewModel.articles.count - 3
        if indexPath.row >= threshold, viewModel.hasMore {
            Task { [weak self] in
                await self?.viewModel.loadArticles()
            }
        }
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(
            at: indexPath,
            animated: true
        )
        let article = viewModel.articles[indexPath.row]
        let detailViewModel = ArticleDetailViewModel(
            article: article
        )

        let detailVC = ArticleDetailViewController(
            viewModel: detailViewModel
        )
        navigationController?.pushViewController(
            detailVC,
            animated: true
        )
    }
}

// MARK: - UITableViewDataSource

extension ArticleListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.articles.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard
            let cell = tableView.dequeueReusableCell(
                withIdentifier: ArticleTableViewCell.reuseIdentifier,
                for: indexPath
            ) as? ArticleTableViewCell
        else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.articles[indexPath.row])
        return cell
    }
}

#if DEBUG
extension TestableNamespace where Base: ArticleListViewController {
    var tableView: UITableView { base.tableView }
    var emptyStateView: InfoView { base.emptyStateView }
    var activityIndicator: UIActivityIndicatorView { base.activityIndicator }
    var recordCountLabel: UILabel { base.recordCountLabel }
    @MainActor
    var searchController: UISearchController { base.searchController }
}
#endif
