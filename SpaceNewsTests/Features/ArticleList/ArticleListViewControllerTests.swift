//
//  ArticleListViewControllerTests.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import XCTest
@testable import SpaceNews

@MainActor
final class ArticleListViewControllerTests: XCTestCase {

    private var viewModelSpy: ArticleListViewModelSpy!
    private var sut: ArticleListViewController!

    override func setUp() {
        super.setUp()
        viewModelSpy = ArticleListViewModelSpy()
        sut = ArticleListViewController(viewModel: viewModelSpy)
    }

    override func tearDown() {
        viewModelSpy = nil
        sut = nil
        super.tearDown()
    }

    // MARK: - viewDidLoad

    func testViewDidLoad_setsTitleAndSearchController() {
        // When
        sut.loadViewIfNeeded()

        // Then
        XCTAssertEqual(sut.title, "Space News")
        XCTAssertEqual(sut.navigationItem.searchController, sut.testable.searchController)
    }

    func testViewDidLoad_callsLoadArticles() async {
        // When
        sut.loadViewIfNeeded()
        try? await Task.sleep(nanoseconds: 50_000_000)

        // Then
        XCTAssertTrue(viewModelSpy.loadArticlesCalled)
    }

    // MARK: - updateUI binding

    func testUpdateUI_whenLoading_showsActivityIndicator() {
        // Given
        sut.loadViewIfNeeded()
        viewModelSpy.isLoading = true

        // When
        viewModelSpy.onUpdate?()

        // Then
        XCTAssertTrue(sut.testable.activityIndicator.isAnimating)
    }

    func testUpdateUI_whenNotLoading_hidesActivityIndicator() {
        // Given
        sut.loadViewIfNeeded()
        viewModelSpy.isLoading = true
        viewModelSpy.onUpdate?()
        viewModelSpy.isLoading = false

        // When
        viewModelSpy.onUpdate?()

        // Then
        XCTAssertFalse(sut.testable.activityIndicator.isAnimating)
    }

    func testUpdateUI_whenInfoMessage_bindsEmptyStateAndShowsIt() {
        // Given
        sut.loadViewIfNeeded()
        let viewData = InfoView.ViewData(
            icon: "🔍",
            title: "No results",
            action: nil
        )
        viewModelSpy.infoMessage = viewData

        // When
        viewModelSpy.onUpdate?()

        // Then
        XCTAssertFalse(sut.testable.emptyStateView.isHidden)
        XCTAssertEqual(sut.testable.emptyStateView.viewData?.icon, "🔍")
        XCTAssertEqual(sut.testable.emptyStateView.viewData?.title, "No results")
    }

    func testUpdateUI_whenNoInfoMessage_hidesEmptyState() {
        // Given
        sut.loadViewIfNeeded()
        viewModelSpy.infoMessage = .init(icon: "🔍", title: "No results", action: nil)
        viewModelSpy.onUpdate?()
        viewModelSpy.infoMessage = nil

        // When
        viewModelSpy.onUpdate?()

        // Then
        XCTAssertTrue(sut.testable.emptyStateView.isHidden)
    }

    func testUpdateUI_setsRecordCountLabel() {
        // Given
        sut.loadViewIfNeeded()
        viewModelSpy.articles = [
            Self.makeArticle(id: 1),
            Self.makeArticle(id: 2)
        ]

        // When
        viewModelSpy.onUpdate?()

        // Then
        XCTAssertEqual(sut.testable.recordCountLabel.text, "2 launches loaded")
    }

    func testUpdateUI_singleArticle_singularLaunch() {
        // Given
        sut.loadViewIfNeeded()
        viewModelSpy.articles = [Self.makeArticle(id: 1)]

        // When
        viewModelSpy.onUpdate?()

        // Then
        XCTAssertEqual(sut.testable.recordCountLabel.text, "1 launch loaded")
    }

    // MARK: - Search bar

    func testSearchBarTextDidChange_callsViewModelSearch() {
        // Given
        sut.loadViewIfNeeded()

        // When
        sut.searchBar(sut.testable.searchController.searchBar, textDidChange: "mars")

        // Then
        XCTAssertEqual(viewModelSpy.searchInvocations.last, "mars")
    }

    func testSearchBarCancelButtonClicked_callsViewModelSearchWithNil() {
        // Given
        sut.loadViewIfNeeded()

        // When
        sut.searchBarCancelButtonClicked(sut.testable.searchController.searchBar)

        // Then
        XCTAssertEqual(viewModelSpy.searchInvocations.count, 1)
        XCTAssertNil(viewModelSpy.searchInvocations.last.flatMap { $0 })
    }

    func testSearchBarSearchButtonClicked_callsViewModelSearch() {
        // Given
        sut.loadViewIfNeeded()
        sut.testable.searchController.searchBar.text = "moon"

        // When
        sut.searchBarSearchButtonClicked(sut.testable.searchController.searchBar)

        // Then
        XCTAssertEqual(viewModelSpy.searchInvocations.last, "moon")
    }

    // MARK: - Table view

    func testTableView_numberOfRowsMatchesViewModelArticles() {
        // Given
        sut.loadViewIfNeeded()
        viewModelSpy.articles = [
            Self.makeArticle(id: 1),
            Self.makeArticle(id: 2),
            Self.makeArticle(id: 3)
        ]
        viewModelSpy.onUpdate?()
        sut.testable.tableView.layoutIfNeeded()

        // When
        let rows = sut.tableView(sut.testable.tableView, numberOfRowsInSection: 0)

        // Then
        XCTAssertEqual(rows, 3)
    }

    func testTableView_cellForRow_configuresCellWithArticle() {
        // Given
        sut.loadViewIfNeeded()
        let article = Self.makeArticle(id: 42, title: "Test Title")
        viewModelSpy.articles = [article]
        viewModelSpy.onUpdate?()
        sut.testable.tableView.layoutIfNeeded()
        let indexPath = IndexPath(row: 0, section: 0)

        // When
        let cell = sut.tableView(sut.testable.tableView, cellForRowAt: indexPath) as? ArticleTableViewCell

        // Then
        XCTAssertNotNil(cell)
        XCTAssertEqual(cell?.testable.titleLabel.text, "Test Title")
    }
}


extension ArticleListViewControllerTests {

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
