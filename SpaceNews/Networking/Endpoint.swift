//
//  Endpoint.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

protocol Endpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var body: Encodable? { get }
    var queryItems: [URLQueryItem]? { get }
    var baseURL: URL { get }
    func urlRequest() -> URLRequest
}

extension Endpoint {
    var baseURL: URL {
        APIConfiguration.baseURL
    }

    var body: Encodable? {
        nil
    }

    var queryItems: [URLQueryItem]? {
        nil
    }

    func urlRequest() -> URLRequest {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: true)
        components?.queryItems = queryItems

        guard let url = components?.url else {
            fatalError("Invalid endpoint URL")
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        if let body = body {
            request.httpBody = try? JSONEncoder().encode(AnyEncodable(body))
        }

        return request
    }
}

struct AnyEncodable: Encodable {
    private let encode: (Encoder) throws -> Void

    init<T: Encodable>(_ wrapped: T) {
        encode = wrapped.encode
    }

    func encode(to encoder: Encoder) throws {
        try encode(encoder)
    }
}
