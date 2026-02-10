//
//  ArticleListViewModelTests.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import XCTest
@testable import SpaceNews

@MainActor
final class ArticleListViewModelTests: XCTestCase {

    private var spy: ArticleRepositorySpy!
    private var sut: ArticleListViewModel!

    override func setUp() {
        super.setUp()
        spy = ArticleRepositorySpy()
        sut = ArticleListViewModel(repository: spy)
    }

    override func tearDown() {
        spy = nil
        sut = nil
        super.tearDown()
    }

    // MARK: - loadArticles

    func testLoadArticles_success_appendsArticlesAndClearsInfoMessage() async {
        // Given
        let article = Self.makeArticle(id: 1, title: "First")
        spy.fetchArticlesResult = {
            ArticlePage(articles: [article], hasMore: true)
        }

        // When
        await sut.loadArticles()

        // Then
        XCTAssertEqual(sut.articles.count, 1)
        XCTAssertEqual(sut.articles.first?.title, "First")
        XCTAssertTrue(sut.hasMore)
        XCTAssertNil(sut.infoMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.testable.searchTerm)
    }

    func testLoadArticles_success_emptyPage_setsNoResultsViewData() async {
        // Given
        spy.fetchArticlesResult = {
            ArticlePage(articles: [], hasMore: false)
        }

        // When
        await sut.loadArticles()

        // Then
        XCTAssertEqual(sut.articles.count, 0)
        XCTAssertFalse(sut.hasMore)
        XCTAssertEqual(sut.infoMessage?.icon, "🔍")
        XCTAssertEqual(sut.infoMessage?.title, "No results")
        XCTAssertNil(sut.infoMessage?.action)
    }

    func testLoadArticles_failure_setsErrorViewDataWithRetryAction() async {
        // Given
        spy.isError = true
        spy.errorType = SpyError.networkFailed

        // When
        await sut.loadArticles()

        // Then
        XCTAssertEqual(sut.infoMessage?.icon, "❌")
        XCTAssertEqual(sut.infoMessage?.title, "Network failed")
        XCTAssertNotNil(sut.infoMessage?.action)
        XCTAssertEqual(sut.infoMessage?.action?.label, "Retry")
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadArticles_whenAlreadyLoading_doesNotCallRepositoryAgain() async {
        // Given
        spy.delayMilliseconds = 300
        spy.fetchArticlesResult = { ArticlePage(articles: [], hasMore: false) }

        // When
        let loadTask = Task { await sut.loadArticles() }

        await sut.loadArticles()
        await loadTask.value

        // Then
        XCTAssertEqual(spy.fetchArticlesCallCount, 1)
    }

    func testLoadArticles_whenNoMore_doesNotFetch() async {
        // Given
        spy.fetchArticlesResult = {
            ArticlePage(articles: [Self.makeArticle()], hasMore: false)
        }
        await sut.loadArticles()
        XCTAssertEqual(spy.fetchArticlesCallCount, 1)

        // When
        await sut.loadArticles()

        // Then
        XCTAssertEqual(spy.fetchArticlesCallCount, 1)
    }

    func testLoadArticles_notifiesOnUpdate() async {
        // Given
        var updateCount = 0
        sut.onUpdate = { updateCount += 1 }
        spy.fetchArticlesResult = { ArticlePage(articles: [], hasMore: false) }

        // When
        await sut.loadArticles()

        // Then
        XCTAssertEqual(updateCount, 2)
    }

    // MARK: - resetArticles

    func testResetArticles_clearsStateAndLoadsFromZero() async {
        // Given
        spy.fetchArticlesResult = {
            ArticlePage(articles: [Self.makeArticle(id: 1)], hasMore: false)
        }
        await sut.loadArticles()
        XCTAssertEqual(sut.articles.count, 1)
        spy.fetchArticlesResult = {
            ArticlePage(articles: [Self.makeArticle(id: 2)], hasMore: false)
        }

        // When
        await sut.resetArticles()

        // Then
        XCTAssertEqual(sut.articles.count, 1)
        XCTAssertEqual(sut.articles.first?.id, 2)
        XCTAssertNil(sut.infoMessage)
    }

    func testResetArticles_whenLoading_clearsLoadingAndStartsNewLoad() async {
        // Given
        spy.delayMilliseconds = 300
        spy.fetchArticlesResult = { ArticlePage(articles: [], hasMore: false) }
        let loadTask = Task { await sut.loadArticles() }
        try? await Task.sleep(nanoseconds: 50_000_000)
        // When
        await sut.resetArticles()
        await loadTask.value

        XCTAssertEqual(spy.fetchArticlesCallCount, 2)
    }

    // MARK: - search

    func testSearch_withLongEnoughQuery_afterDebounce_performsSearch() async {
        // Given
        spy.fetchArticlesResult = { ArticlePage(articles: [], hasMore: false) }

        // When
        sut.search(query: "mars")
        await sut.testable.searchTask?.value
        try? await Task.sleep(nanoseconds: 200_000_000)

        // Then
        XCTAssertEqual(sut.testable.searchTerm, "mars")
    }

    func testSearch_withShortQuery_doesNotUpdateSearchTerm() async {
        // Given
        spy.fetchArticlesResult = { ArticlePage(articles: [], hasMore: false) }

        // When
        sut.search(query: "ab")
        try? await Task.sleep(nanoseconds: 500_000_000)
        await sut.loadArticles()

        // Then
        XCTAssertNil(sut.testable.searchTerm)
    }

    func testSearch_emptyQuery_resetsToEmptySearchState() async {
        // Given
        spy.fetchArticlesResult = { ArticlePage(articles: [], hasMore: false) }
        sut.search(query: "mars")
        try? await Task.sleep(nanoseconds: 1_000_000_000)

        // When (empty search runs immediately, no debounce)
        sut.search(query: "")
        await sut.testable.searchTask?.value
        try? await Task.sleep(nanoseconds: 100_000_000)

        // Then
        XCTAssertNil(sut.testable.searchTerm)
    }

    func testSearch_cancelMidSearch_clearsSearchTaskAndLoadsEmptySearch() async {
        // Given
        spy.fetchArticlesResult = { ArticlePage(articles: [], hasMore: false) }
        spy.delayMilliseconds = 200
        sut.search(query: "mars")
        try? await Task.sleep(nanoseconds: 500_000_000)

        // When (user taps Cancel while search is in progress)
        sut.search(query: "")
        await sut.testable.searchTask?.value
        try? await Task.sleep(nanoseconds: 200_000_000)

        // Then
        XCTAssertNil(sut.testable.searchTerm)
    }

    func testSearch_nonEmpty_setsSearchTask() {
        // Given
        // When
        sut.search(query: "mars")

        // Then
        XCTAssertNotNil(sut.testable.searchTask)
    }

    func testSearch_empty_setsSearchTaskForReset() {
        // Given
        // When
        sut.search(query: "")

        // Then
        XCTAssertNotNil(sut.testable.searchTask)
    }
}

extension ArticleListViewModelTests {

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
