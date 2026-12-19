import Foundation

import WaypointFoundation

/// GraphQL-spørringen vi sender til Enturs reiseplanlegger.
struct DeparturesQuery: Encodable, Sendable {
    let query: String
    let variables: Variables

    struct Variables: Encodable, Sendable {
        let id: String
        let numberOfDepartures: Int
    }

    init(stopID: String, numberOfDepartures: Int) {
        self.query = """
        query StopDepartures($id: String!, $numberOfDepartures: Int!) {
          stopPlace(id: $id) {
            estimatedCalls(numberOfDepartures: $numberOfDepartures) {
              expectedDepartureTime
              realtime
              destinationDisplay { frontText }
              serviceJourney { line { publicCode transportMode } }
            }
          }
        }
        """
        self.variables = Variables(id: stopID, numberOfDepartures: numberOfDepartures)
    }
}

/// Entur svarer med `stopPlace: null` når holdeplassen ikke finnes.
struct DeparturesResponse: Decodable, Sendable {
    let data: ResponseData

    private enum CodingKeys: String, CodingKey {
        case data, errors
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // GraphQL kan sende HTTP 200 med feil og delvis data. Da skal vi vise en feilmelding.
        if let errors = try container.decodeIfPresent([GraphQLError].self, forKey: .errors), !errors.isEmpty {
            throw NetworkError.invalidResponse
        }
        data = try container.decode(ResponseData.self, forKey: .data)
    }

    private struct GraphQLError: Decodable {
        let message: String
    }

    struct ResponseData: Decodable, Sendable {
        let stopPlace: StopPlace?

        private enum CodingKeys: String, CodingKey {
            case stopPlace
        }

        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            stopPlace = try container.decode(StopPlace?.self, forKey: .stopPlace)
        }
    }

    struct StopPlace: Decodable, Sendable {
        let estimatedCalls: [EstimatedCall]
    }

    struct EstimatedCall: Decodable, Sendable {
        let expectedDepartureTime: Date
        let realtime: Bool
        let destinationDisplay: DestinationDisplay?
        let serviceJourney: ServiceJourney
    }

    struct DestinationDisplay: Decodable, Sendable {
        let frontText: String?
    }

    struct ServiceJourney: Decodable, Sendable {
        let line: Line
    }

    struct Line: Decodable, Sendable {
        let publicCode: String?
        let transportMode: String?
    }
}

extension Departure {

    init(from estimatedCall: DeparturesResponse.EstimatedCall) {
        let lineCode: String = estimatedCall.serviceJourney.line.publicCode ?? ""
        let destination: String = estimatedCall.destinationDisplay?.frontText ?? "Unknown destination"
        let transportMode: TransportMode = TransportMode(rawValue: estimatedCall.serviceJourney.line.transportMode ?? "") ?? .unknown

        self.init(id: "\(lineCode)-\(destination)-\(estimatedCall.expectedDepartureTime.timeIntervalSince1970)",
                  lineCode: lineCode,
                  destination: destination,
                  expectedDepartureTime: estimatedCall.expectedDepartureTime,
                  transportMode: transportMode,
                  isRealtime: estimatedCall.realtime)
    }
}
