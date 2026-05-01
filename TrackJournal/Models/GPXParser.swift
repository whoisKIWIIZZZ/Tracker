// SAX-based GPX file parser using Foundation XMLParser.
// Parses <trk> → <trkseg> → <trkpt> elements with lat/lon attributes,
// plus <name> and <time> child elements.

import CoreLocation
import Foundation

final class GPXParser: NSObject, XMLParserDelegate {
    private var tracks: [Track] = []
    private var currentName: String = ""
    private var currentCoordinates: [CLLocationCoordinate2D] = []
    private var currentDate: Date?
    private var currentElementText: String = ""

    // State tracking for nested elements
    private var isInTrk = false
    private var isInTrkSeg = false

    // MARK: - Public API

    static func parse(contentsOf url: URL) -> [Track] {
        guard let parser = XMLParser(contentsOf: url) else { return [] }
        let delegate = GPXParser()
        parser.delegate = delegate
        parser.parse()
        return delegate.tracks
    }

    // MARK: - XMLParserDelegate

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        currentElementText = ""

        switch elementName {
        case "trk":
            isInTrk = true
            currentName = ""
            currentCoordinates = []
            currentDate = nil

        case "trkseg":
            isInTrkSeg = true

        case "trkpt":
            guard isInTrkSeg else { break }
            if let latStr = attributeDict["lat"],
               let lonStr = attributeDict["lon"],
               let lat = Double(latStr),
               let lon = Double(lonStr)
            {
                currentCoordinates.append(
                    CLLocationCoordinate2D(latitude: lat, longitude: lon)
                )
            }

        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        currentElementText += string
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        let trimmed = currentElementText.trimmingCharacters(in: .whitespacesAndNewlines)

        switch elementName {
        case "name":
            if isInTrk {
                currentName = trimmed
            }

        case "time":
            if isInTrkSeg, currentDate == nil, !trimmed.isEmpty {
                currentDate = ISO8601DateFormatter().date(from: trimmed)
            }

        case "trkseg":
            isInTrkSeg = false

        case "trk":
            isInTrk = false
            let track = Track(
                id: UUID(),
                name: currentName.isEmpty ? "Unnamed Track" : currentName,
                date: currentDate ?? Date(),
                coordinates: currentCoordinates
            )
            tracks.append(track)

        default:
            break
        }
    }
}
