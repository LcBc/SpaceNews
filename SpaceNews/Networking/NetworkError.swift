//
//  NetworkError.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case underlying(Error)
}
