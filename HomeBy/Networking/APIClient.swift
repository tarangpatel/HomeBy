// APIClient.swift
// HomeBy
// Lightweight async/await HTTP client.

import Foundation

// MARK: - API Error

enum APIError: LocalizedError {
    case invalidURL
    case noData
    case decodingFailed(Error)
    case serverError(Int, String?)
    case networkUnavailable
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:                  return "The request URL is invalid."
        case .noData:                      return "No data was returned from the server."
        case .decodingFailed(let err):     return "Failed to decode response: \(err.localizedDescription)"
        case .serverError(let code, let msg): return "Server error \(code): \(msg ?? "Unknown")"
        case .networkUnavailable:          return "No internet connection."
        case .unknown(let err):            return err.localizedDescription
        }
    }
}

// MARK: - HTTP Method

enum HTTPMethod: String {
    case GET, POST, PUT, PATCH, DELETE
}

// MARK: - API Request

struct APIRequest {
    let path: String
    let method: HTTPMethod
    let queryItems: [URLQueryItem]?
    let body: Encodable?
    let headers: [String: String]

    init(
        path: String,
        method: HTTPMethod = .GET,
        queryItems: [URLQueryItem]? = nil,
        body: Encodable? = nil,
        headers: [String: String] = [:]
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = body
        self.headers = headers
    }
}

// MARK: - API Client Protocol

protocol APIClientProtocol {
    func send<T: Decodable>(_ request: APIRequest) async throws -> T
}

// MARK: - Real API Client

final class APIClient: APIClientProtocol {
    static let shared = APIClient()

    private let baseURL: String
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(
        baseURL: String = APIConfig.baseURL,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601
    }

    func send<T: Decodable>(_ request: APIRequest) async throws -> T {
        guard var components = URLComponents(string: baseURL + request.path) else {
            throw APIError.invalidURL
        }
        components.queryItems = request.queryItems

        guard let url = components.url else { throw APIError.invalidURL }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        request.headers.forEach { urlRequest.setValue($1, forHTTPHeaderField: $0) }

        if let body = request.body {
            urlRequest.httpBody = try encoder.encode(AnyEncodable(body))
        }

        do {
            let (data, response) = try await session.data(for: urlRequest)
            guard let http = response as? HTTPURLResponse else { throw APIError.noData }
            guard (200..<300).contains(http.statusCode) else {
                let msg = String(data: data, encoding: .utf8)
                throw APIError.serverError(http.statusCode, msg)
            }
            return try decoder.decode(T.self, from: data)
        } catch let error as APIError {
            throw error
        } catch let urlError as URLError where urlError.code == .notConnectedToInternet {
            throw APIError.networkUnavailable
        } catch let decodingError as DecodingError {
            throw APIError.decodingFailed(decodingError)
        } catch {
            throw APIError.unknown(error)
        }
    }
}

// MARK: - Type-erased Encodable helper

private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    init(_ value: Encodable) { _encode = value.encode }
    func encode(to encoder: Encoder) throws { try _encode(encoder) }
}

// MARK: - API Configuration

enum APIConfig {
    // Replace with your real backend URL
    static let baseURL = "https://api.homeby.app/v1"
    static let timeout: TimeInterval = 30
}

// MARK: - Mock API Client (for previews / tests)

final class MockAPIClient: APIClientProtocol {
    var mockResult: Any?
    var shouldFail = false
    var failError: APIError = .networkUnavailable

    func send<T: Decodable>(_ request: APIRequest) async throws -> T {
        if shouldFail { throw failError }
        guard let result = mockResult as? T else { throw APIError.noData }
        return result
    }
}
