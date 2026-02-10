//
//  InfoViewTests.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import XCTest
@testable import SpaceNews

final class InfoViewTests: XCTestCase {

    func testInit_showsDefaultEmojiAndMessage() {
        // Given
        let view = InfoView(frame: .zero)

        // When
        view.layoutIfNeeded()

        // Then
        XCTAssertEqual(view.testable.emojiLabel.text, "🚀")
        XCTAssertEqual(view.testable.messageLabel.text, "Launching results...")
        XCTAssertTrue(view.testable.actionButton.isHidden)
    }

    func testSetViewData_updatesEmojiAndMessage() {
        // Given
        let view = InfoView(frame: .zero)
        view.viewData = .init(icon: "🔍", title: "No results", action: nil)

        // When
        view.layoutIfNeeded()

        // Then
        XCTAssertEqual(view.testable.emojiLabel.text, "🔍")
        XCTAssertEqual(view.testable.messageLabel.text, "No results")
    }

    func testViewDataWithActionNil_hidesActionButton() {
        // Given
        let view = InfoView(frame: .zero)
        view.viewData = .init(icon: "🔍", title: "No results", action: nil)

        // When
        view.layoutIfNeeded()

        // Then
        XCTAssertTrue(view.testable.actionButton.isHidden)
    }

    func testViewDataWithAction_showsActionButtonWithLabel() {
        // Given
        let view = InfoView(frame: .zero)
        view.viewData = .init(icon: "❌", title: "Error", action: .init(label: "Try again", handler: { }))

        // When
        view.layoutIfNeeded()

        // Then
        XCTAssertFalse(view.testable.actionButton.isHidden)
        XCTAssertEqual(view.testable.actionButton.title(for: .normal), "Try again")
    }

    func testActionButtonTap_invokesActionHandler() {
        // Given
        let view = InfoView(frame: .zero)
        var actionInvoked = false
        view.viewData = .init(icon: "❌", title: "Error", action: .init(label: "Retry", handler: { actionInvoked = true }))
        view.layoutIfNeeded()

        // When
        view.testable.actionButton.sendActions(for: .touchUpInside)

        // Then
        XCTAssertTrue(actionInvoked)
    }
}
