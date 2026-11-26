import Foundation

/// HTTP transport for the Raspberry Pi. Add feature-specific operations here
/// once the Pi's routes and payloads are defined.
@MainActor
final class RaspberryPiClient {
    enum RequestError: LocalizedError {
        case invalidBaseURL
        case invalidPath
        case encodingFailed(underlying: Error)
        case transportFailed(underlying: Error)
        case invalidResponse
        case httpStatus(Int)
        case decodingFailed(underlying: Error)

        var errorDescription: String? {
            switch self {
            case .invalidBaseURL:
                return "Enter a valid HTTP or HTTPS address for the Raspberry Pi."
            case .invalidPath:
                return "The Raspberry Pi request has an invalid route."
            case .encodingFailed:
                return "The request could not be prepared."
            case .transportFailed(let underlying):
                switch (underlying as? URLError)?.code {
                case .timedOut:
                    return "The Raspberry Pi took too long to respond."
                case .notConnectedToInternet, .cannotFindHost, .cannotConnectToHost, .networkConnectionLost:
                    return "Could not reach the Raspberry Pi. Check the device address and your network connection."
                default:
                    return "The connection to the Raspberry Pi failed."
                }
            case .invalidResponse:
                return "The Raspberry Pi returned a response that was not HTTP."
            case .httpStatus(let status):
                return "The Raspberry Pi returned HTTP status \(status)."
            case .decodingFailed:
                return "The Raspberry Pi returned data in an unexpected format."
            }
        }
    }

    private enum Method: String {
        case get = "GET"
        case post = "POST"
    }

    private let baseURL: URL
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(baseURL: URL, session: URLSession = .shared) throws {
        guard let components = URLComponents(url: baseURL, resolvingAgainstBaseURL: true),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = components.host, !host.isEmpty,
              components.query == nil, components.fragment == nil else {
            throw RequestError.invalidBaseURL
        }
        self.baseURL = baseURL.absoluteURL
        self.session = session
    }

    func get<Response: Decodable>(_ path: String, as type: Response.Type) async throws -> Response {
        let data = try await perform(path, method: .get)
        return try decode(type, from: data)
    }

    func post<Body: Encodable, Response: Decodable>(
        _ path: String,
        body: Body,
        as type: Response.Type
    ) async throws -> Response {
        let data = try await perform(path, method: .post, body: encode(body))
        return try decode(type, from: data)
    }

    /// Sends a command with an optional JSON payload. A response body is unnecessary.
    func post(_ path: String, body: (any Encodable)? = nil) async throws {
        let payload = try body.map { try encode($0) }
        _ = try await perform(path, method: .post, body: payload)
    }

    private func perform(_ path: String, method: Method, body: Data? = nil) async throws -> Data {
        try Task.checkCancellation()
        let segments = path.split(separator: "/")
        guard !segments.contains("."), !segments.contains(".."),
              !path.contains("?"), !path.contains("#") else {
            throw RequestError.invalidPath
        }
        let url = segments.reduce(baseURL) { url, segment in
            url.appending(component: String(segment))
        }

        var request = URLRequest(url: url, timeoutInterval: 10)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            if Task.isCancelled || error is CancellationError || (error as? URLError)?.code == .cancelled {
                throw CancellationError()
            }
            throw RequestError.transportFailed(underlying: error)
        }
        try Task.checkCancellation()

        guard let response = response as? HTTPURLResponse else {
            throw RequestError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw RequestError.httpStatus(response.statusCode)
        }
        return data
    }

    private func encode(_ value: any Encodable) throws -> Data {
        do {
            return try encoder.encode(value)
        } catch {
            throw RequestError.encodingFailed(underlying: error)
        }
    }

    private func decode<Response: Decodable>(_ type: Response.Type, from data: Data) throws -> Response {
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw RequestError.decodingFailed(underlying: error)
        }
    }
}
