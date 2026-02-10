//
//  ArticleRepository.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

struct ArticlePage {
    let articles: [Article]
    let hasMore: Bool
}

protocol ArticleRepositoryProtocol {
    func fetchArticles(
        offset: Int,
        limit: Int,
        search: String?
    ) async throws -> ArticlePage
    func fetchArticle(id: Int) async throws -> Article
}

final class ArticleRepository: ArticleRepositoryProtocol {
    private let networkService: NetworkServicing

    init(networkService: NetworkServicing = NetworkService()) {
        self.networkService = networkService
    }

    func fetchArticles(
        offset: Int,
        limit: Int,
        search: String?
    ) async throws -> ArticlePage {
        let response: ArticleListResponse = try await networkService.request(
            ArticleEndpoints.list(
                offset: offset,
                limit: limit,
                search: search
            )
        )
        #if DEBUG
        print("[ArticleRepository] fetchArticles(offset: \(offset), limit: \(limit)) -> \(response.results.count) articles, hasMore: \(response.next != nil)")
        #endif
        return ArticlePage(
            articles: response.results,
            hasMore: response.next != nil
        )
    }

    func fetchArticle(id: Int) async throws -> Article {
        let article = try await networkService.request(ArticleEndpoints.detail(id: id)) as Article
        #if DEBUG
        print("[ArticleRepository] fetchArticle(id: \(id)) -> \"\(article.title)\"")
        #endif
        return article
    }
}
