import Foundation
import Observation

@MainActor
@Observable
final class RaspberryPiClient {
    static let boatURL = URL(string: "http://192.168.2.64:8000")!

    enum SteeringConnection: Equatable {
        case disconnected
        case connecting
        case connected
        case disconnecting
        case failed(String)
    }

    private struct SteeringInput: Encodable {
        var x = 0.0
        var y = 0.0
    }

    private(set) var steeringConnection: SteeringConnection = .disconnected
    @ObservationIgnored private var steeringInput = SteeringInput()
    @ObservationIgnored private var steeringSocket: URLSessionWebSocketTask?

    static func boatClient() -> RaspberryPiClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.allowsCellularAccess = false
        configuration.timeoutIntervalForRequest = 10
        var baseURL = boatURL
        #if DEBUG && targetEnvironment(simulator)
        if let value = ProcessInfo.processInfo.environment["CAPSTONE_UI_TEST_PI_PORT"],
           let port = UInt16(value), port > 0 {
            baseURL = URL(string: "http://localhost:\(port)")!
        }
        #endif
        return try! RaspberryPiClient(baseURL: baseURL, session: URLSession(configuration: configuration))
    }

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

    func cameraSocket(accessKey: String) throws -> URLSessionWebSocketTask {
        guard let url = webSocketURL(path: "ws/camera") else {
            throw RequestError.invalidBaseURL
        }
        var request = URLRequest(url: url, timeoutInterval: 10)
        if !accessKey.isEmpty {
            request.setValue("Bearer " + accessKey, forHTTPHeaderField: "Authorization")
        }
        let socket = session.webSocketTask(with: request)
        socket.maximumMessageSize = 1_048_576
        socket.resume()
        return socket
    }

    private func webSocketURL(path: String) -> URL? {
        let url = baseURL.appending(path: path)
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }
        components.scheme = components.scheme?.lowercased() == "https" ? "wss" : "ws"
        return components.url
    }

    func connectSteering() {
        guard steeringSocket == nil else { return }

        guard let url = webSocketURL(path: "ws/control") else {
            steeringConnection = .failed("The Raspberry Pi address is invalid.")
            return
        }

        let socket = session.webSocketTask(with: URLRequest(url: url, timeoutInterval: 10))
        socket.maximumMessageSize = 65_536
        steeringSocket = socket
        steeringConnection = .connecting
        socket.resume()

        Task { await runSteering(socket) }
    }

    func steer(x: Double, y: Double) {
        guard steeringConnection == .connected, x.isFinite, y.isFinite else {
            stopSteering()
            return
        }
        steeringInput = SteeringInput(x: min(1, max(-1, x)), y: min(1, max(-1, y)))
    }

    func stopSteering() {
        steeringInput = SteeringInput()
    }

    func disconnectSteering() {
        stopSteering()
        guard let socket = steeringSocket else {
            steeringConnection = .disconnected
            return
        }
        switch steeringConnection {
        case .connected:
            steeringConnection = .disconnecting
            // Give the sender time for a final neutral frame without waiting indefinitely.
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                guard steeringSocket === socket else { return }
                closeSteering(socket, state: .disconnected)
            }
        case .disconnecting:
            break
        default:
            closeSteering(socket, state: .disconnected)
        }
    }

    private func runSteering(_ socket: URLSessionWebSocketTask) async {
        do {
            try await withThrowingTaskGroup(of: Void.self) { group in
                group.addTask { try await self.sendSteering(socket) }
                group.addTask {
                    // This route sends no application data. Receive detects remote closure.
                    while !Task.isCancelled {
                        _ = try await socket.receive()
                    }
                }
                defer {
                    socket.cancel(with: .goingAway, reason: nil)
                    group.cancelAll()
                }
                _ = try await group.next()
            }
            guard steeringSocket === socket else { return }
            closeSteering(socket, state: .disconnected)
        } catch {
            guard steeringSocket === socket else { return }
            let state: SteeringConnection = steeringConnection == .disconnecting
                ? .disconnected
                : .failed("Check the Pi and Wi-Fi, then reconnect.")
            closeSteering(socket, state: state)
        }
    }

    private func sendSteering(_ socket: URLSessionWebSocketTask) async throws {
        while !Task.isCancelled, steeringSocket === socket {
            let isClosing = steeringConnection == .disconnecting
            let payload = try encode(steeringInput)
            try await socket.send(.string(String(decoding: payload, as: UTF8.self)))
            guard steeringSocket === socket, !Task.isCancelled else { return }
            if isClosing { return }
            if steeringConnection == .connecting {
                steeringConnection = .connected
            }
            // Idle frames also keep the Pi's one-second receive timeout from expiring.
            try await Task.sleep(for: .milliseconds(100))
        }
    }

    private func closeSteering(_ socket: URLSessionWebSocketTask, state: SteeringConnection) {
        socket.cancel(with: .goingAway, reason: nil)
        steeringSocket = nil
        stopSteering()
        steeringConnection = state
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
