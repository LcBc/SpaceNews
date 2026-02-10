//
//  ArticleEndpoints.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

enum ArticleEndpoints: Endpoint {
    case list(offset: Int, limit: Int, search: String?)
    case detail(id: Int)

    var path: String {
        switch self {
        case .list:
            return "/articles"
        case .detail(let id):
            return "/articles/\(id)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .list, .detail:
            return .get
        }
    }

    var body: Encodable? {
        switch self {
        default: return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .list(let offset, let limit, let search):
            var params = [
                URLQueryItem(
                    name: "offset",
                    value: String(offset)
                ),
                URLQueryItem(
                    name: "limit",
                    value: String(limit)
                ),
                URLQueryItem(
                    name: "ordering",
                    value: "-updated_at"
                )
            ]

            if let search = search, !search.isEmpty {
                params.append(URLQueryItem(name: "search", value: search))
            }
            return params
        default:
            return nil
        }
    }
}
