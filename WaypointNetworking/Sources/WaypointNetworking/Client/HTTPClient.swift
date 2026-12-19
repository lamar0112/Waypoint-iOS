import Foundation

import WaypointFoundation

/// Det eneste stedet i appen som snakker med `URLSession`.
///
/// Alle tjenestene følger de samme reglene: fornuftige tidsgrenser, headerne API-et ber om for å
/// identifisere appen, sjekk av statuskode, og feil som gjøres om til `NetworkError` så visningene kan vise dem.
struct HTTPClient: Sendable {

    private let session: URLSession

    init(identificationHeaders: [String: String]) {
        let configuration: URLSessionConfiguration = URLSessionConfiguration.default
        // Lengste ventetid mellom hver bit med data, og lengste tid for hele forespørselen
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 30
        // URLSession følger METs Expires og bruker Last-Modified til å sjekke om et lagret varsel er endret.
        configuration.requestCachePolicy = .useProtocolCachePolicy
        configuration.httpAdditionalHeaders = identificationHeaders
        self.session = URLSession(configuration: configuration)
    }

    func get<Response: Decodable>(_ responseType: Response.Type,
                                  from url: URL,
                                  decoder: JSONDecoder = JSONDecoder()) async throws -> Response {
        try await send(URLRequest(url: url), expecting: responseType, decoder: decoder)
    }

    func post<Body: Encodable, Response: Decodable>(_ body: Body,
                                                    to url: URL,
                                                    expecting responseType: Response.Type,
                                                    decoder: JSONDecoder = JSONDecoder()) async throws -> Response {
        var request: URLRequest = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        return try await send(request, expecting: responseType, decoder: decoder)
    }

    // MARK: - Privat

    private func send<Response: Decodable>(_ request: URLRequest,
                                           expecting responseType: Response.Type,
                                           decoder: JSONDecoder) async throws -> Response {
        let (data, response) = try await performRequest(request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(responseType, from: data)
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.decodingFailed
        }
    }

    /// Gjør `URLError` om til feil resten av appen forstår.
    /// En avbrutt forespørsel blir `CancellationError`, så visningene kan overse den i stedet for å vise en feil.
    private func performRequest(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch let urlError as URLError {
            switch urlError.code {
            case .cancelled:
                throw CancellationError()
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                throw NetworkError.offline
            case .timedOut:
                throw NetworkError.timedOut
            default:
                throw NetworkError.requestFailed
            }
        }
    }
}
