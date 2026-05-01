// Canvas-based thumbnail view that renders a GPS track as a colored line drawing.
// Uses gradient stroke, transparent card background, and subtle shadow.

import CoreLocation
import SwiftUI

struct TrackThumbnail: View {
    let coordinates: [CLLocationCoordinate2D]
    let color: Color

    var body: some View {
        Canvas { context, size in
            guard coordinates.count >= 2 else {
                if coordinates.count == 1 {
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    let dot = Path(ellipseIn: CGRect(x: center.x - 3, y: center.y - 3, width: 6, height: 6))
                    context.fill(dot, with: .color(color))
                }
                return
            }

            let minLat = coordinates.map(\.latitude).min()!
            let maxLat = coordinates.map(\.latitude).max()!
            let minLon = coordinates.map(\.longitude).min()!
            let maxLon = coordinates.map(\.longitude).max()!

            let latRange = maxLat - minLat
            let lonRange = maxLon - minLon
            let padding: CGFloat = 6

            func normalize(coord: CLLocationCoordinate2D) -> CGPoint {
                let x: CGFloat
                let y: CGFloat

                if lonRange > 0 {
                    x = padding + CGFloat((coord.longitude - minLon) / lonRange) * (size.width - padding * 2)
                } else {
                    x = size.width / 2
                }

                if latRange > 0 {
                    y = padding + CGFloat((maxLat - coord.latitude) / latRange) * (size.height - padding * 2)
                } else {
                    y = size.height / 2
                }

                return CGPoint(x: x, y: y)
            }

            var path = Path()
            let first = normalize(coord: coordinates[0])
            path.move(to: first)

            for i in 1..<coordinates.count {
                path.addLine(to: normalize(coord: coordinates[i]))
            }

            // Subtle glow: thicker semi-transparent stroke underneath
            context.stroke(
                path,
                with: .color(color.opacity(0.25)),
                style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
            )

            // Main gradient stroke
            let gradient = Gradient(colors: [
                color.opacity(0.5),
                color,
                color.opacity(0.7),
            ])
            let shading = GraphicsContext.Shading.linearGradient(
                gradient,
                startPoint: CGPoint(x: 0, y: 0),
                endPoint: CGPoint(x: size.width, y: size.height)
            )
            context.stroke(
                path,
                with: shading,
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 72, height: 72)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    let sample = Track.sampleTracks[0]
    HStack(spacing: 8) {
        TrackThumbnail(coordinates: sample.coordinates, color: .blue)
        TrackThumbnail(coordinates: Track.sampleTracks[1].coordinates, color: .orange)
        TrackThumbnail(coordinates: Track.sampleTracks[2].coordinates, color: .green)
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
