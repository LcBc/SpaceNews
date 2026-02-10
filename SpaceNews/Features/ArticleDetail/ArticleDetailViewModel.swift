//
//  ArticleDetailViewModel.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

@MainActor
protocol ArticleDetailViewModelProtocol: AnyObject {
    var article: Article { get }
}

@MainActor
final class ArticleDetailViewModel: ArticleDetailViewModelProtocol {
    let article: Article

    init(article: Article) {
        self.article = article
    }
}
