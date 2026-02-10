//
//  NetworkService.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import Foundation

protocol NetworkServicing {
    func request<T: Decodable>(_ endpoint: some Endpoint) async throws -> T
}

final class NetworkService: NetworkServicing {
    private let session: URLSession

    init(session: URLSession = .shared) {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = APIConfiguration.timeout
        self.session = URLSession(
            configuration: config
        )
    }

    func request<T: Decodable>(_ endpoint: some Endpoint) async throws -> T {
        let request = endpoint.urlRequest()

        #if DEBUG
        print("[NetworkService] \(request.httpMethod ?? "?") \(request.url?.absoluteString ?? "?")")
        #endif

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        #if DEBUG
        print("[NetworkService] Response status: \(httpResponse.statusCode), data length: \(data.count)")
        if let json = String(
            data: data,
            encoding: .utf8
        ), json.count <= 2000 {
            print("[NetworkService] Body: \(json)")
        } else if let json = String(
            data: data,
            encoding: .utf8
        ) {
            print("[NetworkService] Body (first 1000 chars): \(String(json.prefix(1000)))...")
        }
        #endif

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            let decoded = try JSONDecoder().decode(
                T.self,
                from: data
            )
            #if DEBUG
            print("[NetworkService] Decoded: \(T.self) successfully")
            #endif
            return decoded
        } catch {
            throw NetworkError.decodingError(error)
        }
    }
}
