//
//  ArticleTableViewCellTests.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import XCTest
@testable import SpaceNews

final class ArticleTableViewCellTests: XCTestCase {

    func testConfigure_setsAllValuesFromArticle() {
        // Given
        let article = Article(
            id: 1,
            title: "Test Article Title",
            authors: [
                ArticleAuthor(
                    name: "Jane Doe",
                    socials: nil
                )
            ],
            url: "https://example.com",
            imageUrl: "https://example.com/thumb.png",
            newsSite: "SpaceNews",
            summary: "Summary",
            publishedAt: "2026-02-07T12:00:00Z",
            updatedAt: "2026-02-07T12:00:00Z",
            featured: false,
            launches: [],
            events: []
        )
        let cell = ArticleTableViewCell(
            style: .default,
            reuseIdentifier: nil
        )
        cell.frame = CGRect(
            x: 0,
            y: 0,
            width: 375,
            height: 120
        )
        cell.layoutIfNeeded()

        // When
        cell.configure(with: article)

        // Then
        XCTAssertEqual(
            cell.testable.titleLabel.text,
            "Test Article Title"
        )
        XCTAssertEqual(
            cell.testable.siteLabel.text,
            "SpaceNews"
        )
        XCTAssertEqual(
            cell.testable.authorLabel.text,
            "Jane Doe"
        )
        XCTAssertEqual(
            cell.testable.thumbnailView.url,
            "https://example.com/thumb.png"
        )
    }

    func testPrepareForReuse_resetsThumbnail() {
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
            url: "https://example.com",
            imageUrl: "https://example.com/image.png",
            newsSite: "Site",
            summary: "Summary",
            publishedAt: "2026-02-07T12:00:00Z",
            updatedAt: "2026-02-07T12:00:00Z",
            featured: false,
            launches: [],
            events: []
        )
        let cell = ArticleTableViewCell(
            style: .default,
            reuseIdentifier: nil
        )
        cell.frame = CGRect(
            x: 0,
            y: 0,
            width: 375,
            height: 120
        )
        cell.layoutIfNeeded()
        cell.configure(with: article)

        // When
        cell.prepareForReuse()

        // Then
        XCTAssertNil(cell.testable.thumbnailView.url)
    }
}
