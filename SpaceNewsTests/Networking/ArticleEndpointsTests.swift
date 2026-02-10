//
//  ArticleEndpointsTests.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import XCTest
@testable import SpaceNews

final class ArticleEndpointsTests: XCTestCase {

    func testList_producesExpectedURLRequest() {
        // Given
        let endpoint = ArticleEndpoints.list(
            offset: 0,
            limit: 20,
            search: "test"
        )

        // When
        let request = endpoint.urlRequest()

        // Then
        XCTAssertEqual(request.httpMethod,"GET")
        XCTAssertEqual(request.url?.path,"/v4/articles")
        XCTAssertTrue(request.url?.absoluteString.contains("offset=0") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("limit=20") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("ordering=-updated_at") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("search=test") ?? false)
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"),"application/json")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"),"application/json")

    }

    func testListWithOffset_producesExpectedURLRequest() {
        // Given
        let endpoint = ArticleEndpoints.list(
            offset: 20,
            limit: 20,
            search: "test"
        )

        // When
        let request = endpoint.urlRequest()

        // Then
        XCTAssertEqual(
            request.httpMethod,
            "GET"
        )
        XCTAssertEqual(
            request.url?.path,
            "/v4/articles"
        )
        XCTAssertTrue(request.url?.absoluteString.contains("offset=20") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("limit=20") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("ordering=-updated_at") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("search") ?? false)
    }

    func testDetail_producesExpectedURLRequest() {
        // Given
        let endpoint = ArticleEndpoints.detail(id: 10)

        // When
        let request = endpoint.urlRequest()

        // Then
        XCTAssertEqual(request.httpMethod,"GET")
        XCTAssertEqual(request.url?.path,"/v4/articles/10")
        XCTAssertNil(request.url?.query)
    }

    func testListWithNilSearch_producesExpectedURLRequest() {
        // Given
        let endpoint = ArticleEndpoints.list(
            offset: 20,
            limit: 20,
            search: nil
        )

        // When
        let request = endpoint.urlRequest()

        // Then
        XCTAssertEqual(
            request.httpMethod,
            "GET"
        )
        XCTAssertEqual(
            request.url?.path,
            "/v4/articles"
        )
        XCTAssertTrue(request.url?.absoluteString.contains("offset=20") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("limit=20") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("ordering=-updated_at") ?? false)
        XCTAssertFalse(request.url?.absoluteString.contains("search") ?? true)
    }

    func testListWithEmptySearch_producesExpectedURLRequest() {
        // Given
        let endpoint = ArticleEndpoints.list(
            offset: 20,
            limit: 20,
            search: nil
        )

        // When
        let request = endpoint.urlRequest()

        // Then
        XCTAssertEqual(
            request.httpMethod,
            "GET"
        )
        XCTAssertEqual(
            request.url?.path,
            "/v4/articles"
        )
        XCTAssertTrue(request.url?.absoluteString.contains("offset=20") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("limit=20") ?? false)
        XCTAssertTrue(request.url?.absoluteString.contains("ordering=-updated_at") ?? false)
        XCTAssertFalse(request.url?.absoluteString.contains("search") ?? true)
    }
}
