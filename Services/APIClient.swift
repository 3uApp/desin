//
//  APIClient.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

final class APIClient {
    static let shared = APIClient()
    private init() {}

    func get<T: Decodable>(_ endpoint: String) async throws -> T {
        let url = AppConfig.apiBaseURL.appendingPathComponent(endpoint)
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}
