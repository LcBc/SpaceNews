//
//  ArticleRepositorySpy.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation
@testable import SpaceNews

enum SpyError: Error, LocalizedError {
    case networkFailed
    var errorDescription: String? { "Network failed" }
}

final class ArticleRepositorySpy: ArticleRepositoryProtocol {

    private(set) var fetchArticlesCallCount = 0
    private(set) var fetchArticlesInvocations: [(offset: Int, limit: Int)] = []

    /// Simulates network latency. When > 0, fetchArticles sleeps this many milliseconds before returning or throwing.
    var delayMilliseconds: UInt64 = 0

    /// When true, fetchArticles throws errorType (or SpyError.networkFailed if errorType is nil) after the delay.
    var isError = false
    var errorType: Error?

    var fetchArticlesResult: () async throws -> ArticlePage = {
        ArticlePage(articles: [], hasMore: false)
    }

    func fetchArticles(
        offset: Int,
        limit: Int,
        search: String?
    ) async throws -> ArticlePage {
        fetchArticlesCallCount += 1
        fetchArticlesInvocations.append((offset: offset, limit: limit))

        if delayMilliseconds > 0 {
            try await Task.sleep(nanoseconds: delayMilliseconds * 1_000_000)
        }

        if isError {
            throw errorType ?? SpyError.networkFailed
        }
        return try await fetchArticlesResult()
    }

    private(set) var fetchArticleCallCount = 0
    private(set) var fetchArticleInvocations: [Int] = []
    var fetchArticleResult: () async throws -> Article = {
        ArticleRepositorySpy.makeArticle(id: 0, title: "Fixture")
    }

    func fetchArticle(id: Int) async throws -> Article {
        fetchArticleCallCount += 1
        fetchArticleInvocations.append(id)
        return try await fetchArticleResult()
    }
}

extension ArticleRepositorySpy {

    static func makeArticle(
        id: Int = 0,
        title: String = "Fixture Article",
        authors: [ArticleAuthor] = [ArticleAuthor(name: "Author", socials: nil)],
        url: String = "https://example.com",
        imageUrl: String = "https://example.com/image.png",
        newsSite: String = "Test Site",
        summary: String = "Summary",
        publishedAt: String = "2026-02-07T10:00:00Z",
        updatedAt: String = "2026-02-07T12:00:00Z",
        featured: Bool = false,
        launches: [ArticleLaunch] = [],
        events: [ArticleEvent] = []
    ) -> Article {
        Article(
            id: id,
            title: title,
            authors: authors,
            url: url,
            imageUrl: imageUrl,
            newsSite: newsSite,
            summary: summary,
            publishedAt: publishedAt,
            updatedAt: updatedAt,
            featured: featured,
            launches: launches,
            events: events
        )
    }
}
