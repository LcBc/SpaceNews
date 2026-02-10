//
//  ArticleListViewModelSpy.swift
//  SpaceNewsTests
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation
@testable import SpaceNews

@MainActor
final class ArticleListViewModelSpy: ArticleListViewModelProtocol {

    var articles: [Article] = []
    var isLoading = false
    var hasMore = true
    var infoMessage: InfoView.ViewData?
    var onUpdate: (() -> Void)?

    private(set) var loadArticlesCalled = false
    private(set) var resetArticlesCalled = false
    private(set) var searchCalled = false
    private(set) var searchInvocations: [String?] = []

    func loadArticles() async {
        loadArticlesCalled = true
        onUpdate?()
    }

    func resetArticles() async {
        resetArticlesCalled = true
        onUpdate?()
    }

    func search(query: String?) {
        searchCalled = true
        searchInvocations.append(query)
    }
}
