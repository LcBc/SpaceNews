//
//  Article.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

struct Article: Decodable {
    let id: Int
    let title: String
    let authors: [ArticleAuthor]
    let url: String
    let imageUrl: String
    let newsSite: String
    let summary: String
    let publishedAt: String
    let updatedAt: String
    let featured: Bool
    let launches: [ArticleLaunch]
    let events: [ArticleEvent]

    enum CodingKeys: String, CodingKey {
        case id, title, authors, url, summary, featured, launches, events
        case imageUrl = "image_url"
        case newsSite = "news_site"
        case publishedAt = "published_at"
        case updatedAt = "updated_at"
    }
}

struct ArticleAuthor: Decodable {
    let name: String
    let socials: AuthorSocials?
}

struct AuthorSocials: Decodable {
    let x: String?
    let youtube: String?
    let instagram: String?
    let linkedin: String?
    let mastodon: String?
    let bluesky: String?
}

struct ArticleLaunch: Decodable {
    let launchId: String
    let provider: String

    enum CodingKeys: String, CodingKey {
        case provider
        case launchId = "launch_id"
    }
}

struct ArticleEvent: Decodable {
    let eventId: Int
    let provider: String

    enum CodingKeys: String, CodingKey {
        case provider
        case eventId = "event_id"
    }
}
