//
//  ArticleListResponse.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

struct ArticleListResponse: Decodable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [Article]
}
