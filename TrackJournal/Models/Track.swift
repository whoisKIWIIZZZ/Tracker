// Track data model with sample data for Phase 1 development.

import CoreLocation
import Foundation

struct Track: Identifiable {
    let id: UUID
    let name: String
    let date: Date
    let coordinates: [CLLocationCoordinate2D]

    var distanceKm: Double {
        guard coordinates.count >= 2 else { return 0 }
        var total: Double = 0
        for i in 0..<(coordinates.count - 1) {
            let a = CLLocation(latitude: coordinates[i].latitude, longitude: coordinates[i].longitude)
            let b = CLLocation(latitude: coordinates[i + 1].latitude, longitude: coordinates[i + 1].longitude)
            total += b.distance(from: a)
        }
        return total / 1000.0
    }
}

// MARK: - Sample data (Phase 1)

extension Track {
    static let sampleTracks: [Track] = [
        Track(
            id: UUID(),
            name: "Tokyo Exploration",
            date: Date(timeIntervalSince1970: 1704067200),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.6762, longitude: 139.6503),
                CLLocationCoordinate2D(latitude: 35.6892, longitude: 139.6917),
                CLLocationCoordinate2D(latitude: 35.7100, longitude: 139.8107),
                CLLocationCoordinate2D(latitude: 35.6800, longitude: 139.7690),
                CLLocationCoordinate2D(latitude: 35.6580, longitude: 139.7450),
                CLLocationCoordinate2D(latitude: 35.6892, longitude: 139.6917),
            ]
        ),
        Track(
            id: UUID(),
            name: "Highway Run",
            date: Date(timeIntervalSince1970: 1704153600),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.6762, longitude: 139.6503),
                CLLocationCoordinate2D(latitude: 35.4437, longitude: 139.6380),
                CLLocationCoordinate2D(latitude: 35.1000, longitude: 136.9000),
                CLLocationCoordinate2D(latitude: 34.6937, longitude: 135.5023),
            ]
        ),
        Track(
            id: UUID(),
            name: "Yokohama Bay Loop",
            date: Date(timeIntervalSince1970: 1704240000),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.4437, longitude: 139.6380),
                CLLocationCoordinate2D(latitude: 35.4500, longitude: 139.6500),
                CLLocationCoordinate2D(latitude: 35.4400, longitude: 139.6700),
                CLLocationCoordinate2D(latitude: 35.4300, longitude: 139.6600),
                CLLocationCoordinate2D(latitude: 35.4437, longitude: 139.6380),
            ]
        ),
        Track(
            id: UUID(),
            name: "Shibuya Walk",
            date: Date(timeIntervalSince1970: 1704326400),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.6580, longitude: 139.7016),
                CLLocationCoordinate2D(latitude: 35.6610, longitude: 139.7000),
                CLLocationCoordinate2D(latitude: 35.6650, longitude: 139.7100),
                CLLocationCoordinate2D(latitude: 35.6630, longitude: 139.7150),
                CLLocationCoordinate2D(latitude: 35.6590, longitude: 139.7120),
            ]
        ),
        Track(
            id: UUID(),
            name: "Shinjuku Evening",
            date: Date(timeIntervalSince1970: 1704412800),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.6892, longitude: 139.7000),
                CLLocationCoordinate2D(latitude: 35.6950, longitude: 139.7050),
                CLLocationCoordinate2D(latitude: 35.7000, longitude: 139.6900),
                CLLocationCoordinate2D(latitude: 35.6930, longitude: 139.6800),
            ]
        ),
        Track(
            id: UUID(),
            name: "Coast to Mountain",
            date: Date(timeIntervalSince1970: 1704499200),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.1000, longitude: 139.6000),
                CLLocationCoordinate2D(latitude: 35.2000, longitude: 139.5000),
                CLLocationCoordinate2D(latitude: 35.3500, longitude: 139.3500),
                CLLocationCoordinate2D(latitude: 35.5000, longitude: 139.2000),
                CLLocationCoordinate2D(latitude: 35.6200, longitude: 139.1000),
            ]
        ),
        Track(
            id: UUID(),
            name: "Park Morning Jog",
            date: Date(timeIntervalSince1970: 1704585600),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.7100, longitude: 139.8107),
                CLLocationCoordinate2D(latitude: 35.7110, longitude: 139.8150),
                CLLocationCoordinate2D(latitude: 35.7080, longitude: 139.8180),
                CLLocationCoordinate2D(latitude: 35.7060, longitude: 139.8130),
                CLLocationCoordinate2D(latitude: 35.7100, longitude: 139.8107),
            ]
        ),
        Track(
            id: UUID(),
            name: "River Path",
            date: Date(timeIntervalSince1970: 1704672000),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.6800, longitude: 139.7690),
                CLLocationCoordinate2D(latitude: 35.6750, longitude: 139.7800),
                CLLocationCoordinate2D(latitude: 35.6700, longitude: 139.7950),
                CLLocationCoordinate2D(latitude: 35.6650, longitude: 139.8050),
            ]
        ),
        Track(
            id: UUID(),
            name: "Night Drive",
            date: Date(timeIntervalSince1970: 1704758400),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.6892, longitude: 139.6917),
                CLLocationCoordinate2D(latitude: 35.6000, longitude: 139.7500),
                CLLocationCoordinate2D(latitude: 35.5500, longitude: 139.7800),
                CLLocationCoordinate2D(latitude: 35.4800, longitude: 139.7200),
                CLLocationCoordinate2D(latitude: 35.4000, longitude: 139.6500),
            ]
        ),
        Track(
            id: UUID(),
            name: "Weekend Hike",
            date: Date(timeIntervalSince1970: 1704844800),
            coordinates: [
                CLLocationCoordinate2D(latitude: 35.6200, longitude: 139.1000),
                CLLocationCoordinate2D(latitude: 35.6400, longitude: 139.0500),
                CLLocationCoordinate2D(latitude: 35.6600, longitude: 138.9900),
                CLLocationCoordinate2D(latitude: 35.6800, longitude: 138.9300),
                CLLocationCoordinate2D(latitude: 35.7000, longitude: 138.8700),
            ]
        ),
    ]
}
