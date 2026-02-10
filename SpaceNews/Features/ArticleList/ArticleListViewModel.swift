//
//  ArticleListViewModel.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

@MainActor
protocol ArticleListViewModelProtocol: AnyObject {
    var articles: [Article] { get }
    var isLoading: Bool { get }
    var hasMore: Bool { get }
    var infoMessage: InfoView.ViewData? { get }
    var onUpdate: (() -> Void)? { get set }

    func loadArticles() async
    func resetArticles() async
    func search(query: String?)
}

@MainActor
final class ArticleListViewModel: ArticleListViewModelProtocol {

    enum LocalConstants {
        static let pageSize = 20
        static let searchDebounceInterval: TimeInterval = 0.35
        static let searchDebounceNanoseconds: UInt64 = 350_000_000
        static let searchMinimunSize = 3
    }

    var articles: [Article] = []
    var isLoading = false
    var hasMore = true
    var infoMessage: InfoView.ViewData?

    var onUpdate: (() -> Void)?

    private let repository: ArticleRepositoryProtocol
    private var currentOffset = 0
    fileprivate var searchTerm: String?
    fileprivate var searchTask: Task<Void, Never>?

    init(repository: ArticleRepositoryProtocol = ArticleRepository()) {
        self.repository = repository
    }

    func search(query: String?) {
        searchTask?.cancel()

        let trimmed = query?.trimmingCharacters(in: .whitespacesAndNewlines)
        let isEmpty = trimmed?.isEmpty ?? true

        if isEmpty {
            searchTerm = nil
            searchTask = Task {
                await resetArticles()
            }
            return
        }

        let queryToSearch = query
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: LocalConstants.searchDebounceNanoseconds)
            guard !Task.isCancelled else { return }
            await self?.performSearchAndLoad(query: queryToSearch)
        }
    }

    private func performSearchAndLoad(query: String?) async {
        let trimmed = query?.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = trimmed?.isEmpty == true ? nil : trimmed
        guard
            searchTerm != value,
            (value?.count ?? 0) >= LocalConstants.searchMinimunSize || value?.isEmpty ?? true
        else {
            return
        }
        searchTerm = value
        await resetArticles()
    }

    func loadArticles() async {
        guard
            hasMore,
            !isLoading
        else {
            return
        }

        isLoading = true
        onUpdate?()

        do {
            let page = try await repository.fetchArticles(
                offset: currentOffset,
                limit: LocalConstants.pageSize,
                search: searchTerm
            )

            guard !Task.isCancelled else {
                isLoading = false
                onUpdate?()
                return
            }

            articles.append(
                contentsOf: page.articles
            )

            hasMore = page.hasMore
            currentOffset += page.articles.count
            if articles.count == 0 {
                infoMessage = .init(icon: "🔍", title: "No results", action: nil)
            } else {
                infoMessage = nil
            }
            isLoading = false
            onUpdate?()
        } catch {
            guard !Task.isCancelled else {
                isLoading = false
                onUpdate?()
                return
            }
            isLoading = false
            infoMessage = .init(
                icon: "❌",
                title: error.localizedDescription,
                action: .init(label: "Retry", handler: { [weak self] in
                    Task {
                        await self?.loadArticles()
                    }
                })
            )
            onUpdate?()
        }
    }

    func resetArticles() async {
        isLoading = false
        onUpdate?()
        infoMessage = nil
        currentOffset = 0
        hasMore = true
        articles = []
        await loadArticles()
    }
}

#if DEBUG
extension ArticleListViewModel: TestableNamespaceConvertible {}
extension TestableNamespace where Base: ArticleListViewModel {
    @MainActor
    var searchTask: Task<Void, Never>? { base.searchTask }
    @MainActor
    var searchTerm: String? { base.searchTerm }
}
#endif
