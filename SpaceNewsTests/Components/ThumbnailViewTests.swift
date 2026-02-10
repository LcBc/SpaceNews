//
//  ThumbnailViewTests.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import XCTest
@testable import SpaceNews

final class ThumbnailViewTests: XCTestCase {

    private static let placeholderEmojis = ["🚀", "🛸", "🌙", "⭐", "🌍", "🛰️", "🌟", "☄️", "🪐", "🌌", "🧑‍🚀"]

    func testInit_showsPlaceholderEmoji() {
        // Given
        let view = ThumbnailView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 40,
                height: 40
            )
        )

        // When
        view.layoutIfNeeded()

        // Then
        XCTAssertTrue(Self.placeholderEmojis.contains(view.testable.placeholderLabel.text ?? ""))
        XCTAssertFalse(view.testable.placeholderLabel.isHidden)
    }

    func testReset_clearsUrl() {
        // Given
        let view = ThumbnailView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 40,
                height: 40
            )
        )
        view.url = "https://example.com/image.png"

        // When
        view.reset()

        // Then
        XCTAssertNil(view.url)
    }

    func testReset_showsPlaceholder() {
        // Given
        let view = ThumbnailView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 40,
                height: 40
            )
        )
        view.url = "https://example.com/image.png"
        view.reset()

        // When
        view.layoutIfNeeded()

        // Then
        XCTAssertFalse(view.testable.placeholderLabel.isHidden)
    }

    func testSetUrlToEmpty_doesNotCrash() {
        // Given
        let view = ThumbnailView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 40,
                height: 40
            )
        )

        // When
        view.url = ""
        view.url = nil
        view.layoutIfNeeded()

        // Then
        XCTAssertFalse(view.testable.placeholderLabel.isHidden)
        XCTAssertNil(view.testable.imageView.image)
        XCTAssertTrue(view.testable.imageView.isHidden)
    }

    func testSetUrlToInvalid_doesNotCrash() {
        // Given
        let view = ThumbnailView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 40,
                height: 40
            )
        )

        // When
        view.url = "not-a-valid-url"
        view.layoutIfNeeded()

        // Then
        XCTAssertFalse(view.testable.placeholderLabel.isHidden)
        XCTAssertNil(view.testable.imageView.image)
        XCTAssertTrue(view.testable.imageView.isHidden)
    }
}
