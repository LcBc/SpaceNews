//
//  APIConfiguration.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

struct APIConfiguration {
    static let baseURL = URL(string: "https://api.spaceflightnewsapi.net/v4")!
    static let timeout: TimeInterval = 30
}
