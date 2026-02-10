//
//  ArticleDetailViewControllerTests.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import XCTest
@testable import SpaceNews

@MainActor
final class ArticleDetailViewControllerTests: XCTestCase {

    func testViewDidLoad_configuresAllViewsFromArticle() {
        // Given
        let article = Article(
            id: 1,
            title: "My Space Article",
            authors: [
                ArticleAuthor(
                    name: "John Smith",
                    socials: nil
                ),
                ArticleAuthor(
                    name: "Jane Doe",
                    socials: nil
                )
            ],
            url: "https://example.com/article",
            imageUrl: "https://example.com/hero.png",
            newsSite: "NASA",
            summary: "A great summary here",
            publishedAt: "2026-02-07T10:00:00Z",
            updatedAt: "2026-02-07T12:00:00Z",
            featured: false,
            launches: [],
            events: []
        )
        let viewModel = ArticleDetailViewModel(article: article)
        let sut = ArticleDetailViewController(viewModel: viewModel)

        // When
        sut.loadViewIfNeeded()

        // Then
        XCTAssertEqual(sut.testable.titleLabel.text,"My Space Article")
        XCTAssertEqual(sut.testable.summaryLabel.text,"A great summary here")
        XCTAssertEqual(sut.testable.heroImageView.url,"https://example.com/hero.png")
        let meta = sut.testable.metaLabel.text ?? ""
        XCTAssertTrue(meta.contains("NASA"))
        XCTAssertTrue(meta.contains("John Smith"))
        XCTAssertTrue(meta.contains("Jane Doe"))
        XCTAssertEqual(sut.testable.readMoreButton.title(for: .normal),"Read in browser")
    }

    func testReadMoreButtonTap_presentsSafariViewController() {
        // Given
        let article = Article(
            id: 1,
            title: "Title",
            authors: [
                ArticleAuthor(
                    name: "Author",
                    socials: nil
                )
            ],
            url: "https://example.com/article",
            imageUrl: "https://example.com/image.png",
            newsSite: "Site",
            summary: "Summary",
            publishedAt: "2026-02-07T10:00:00Z",
            updatedAt: "2026-02-07T12:00:00Z",
            featured: false,
            launches: [],
            events: []
        )
        let viewModel = ArticleDetailViewModel(article: article)
        let sut = ArticleDetailViewController(viewModel: viewModel)

        sut.loadViewIfNeeded()
        XCTAssertNil(sut.testable.safariViewController)

        // When
        sut.testable.readMoreButton.sendActions(for: .touchUpInside)

        // Then
        XCTAssertNotNil(sut.testable.safariViewController)
    }

    func testSafariViewControllerDidFinish_clearsSafariViewController() {
        // Given
        let article = Article(
            id: 1,
            title: "Title",
            authors: [
                ArticleAuthor(
                    name: "Author",
                    socials: nil
                )
            ],
            url: "https://example.com/article",
            imageUrl: "https://example.com/image.png",
            newsSite: "Site",
            summary: "Summary",
            publishedAt: "2026-02-07T10:00:00Z",
            updatedAt: "2026-02-07T12:00:00Z",
            featured: false,
            launches: [],
            events: []
        )
        let viewModel = ArticleDetailViewModel(article: article)
        let sut = ArticleDetailViewController(viewModel: viewModel)

        sut.loadViewIfNeeded()
        sut.testable.readMoreButton.sendActions(for: .touchUpInside)

        guard let safari = sut.testable.safariViewController else {
            XCTFail("Safari view controller should be set after tapping Read in browser")
            return
        }

        // When
        sut.safariViewControllerDidFinish(safari)

        // Then
        XCTAssertNil(sut.testable.safariViewController)
    }
}
