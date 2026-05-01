// Top statistics bar showing total distance, track count, and avg/min/max distances.

import SwiftUI

struct StatisticsView: View {
    let tracks: [Track]

    private var totalDistance: Double {
        tracks.reduce(0) { $0 + $1.distanceKm }
    }

    private var trackCount: Int {
        tracks.count
    }

    private var avgDistance: Double {
        guard trackCount > 0 else { return 0 }
        return totalDistance / Double(trackCount)
    }

    private var minDistance: Double {
        tracks.map(\.distanceKm).min() ?? 0
    }

    private var maxDistance: Double {
        tracks.map(\.distanceKm).max() ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .lastBaseline) {
                Text("Journal")
                    .font(.largeTitle)
                    .italic()
                    .fontWeight(.bold)

                Spacer()

                Text("\(trackCount) ACTIVITIES")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.secondary.opacity(0.1), in: Capsule())
            }

            Text(totalDistance.formatted(.number.precision(.fractionLength(0))))
                .font(.system(size: 52, weight: .heavy, design: .rounded))
                .foregroundStyle(.primary)
            + Text(" KM")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)

            HStack(spacing: 0) {
                StatLabel(title: "Avg", value: String(format: "%.1f", avgDistance))
                StatLabel(title: "Min", value: String(format: "%.1f", minDistance))
                StatLabel(title: "Max", value: String(format: "%.1f", maxDistance))
            }
            .font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 12)
        .padding(.top, 12)
    }
}

private struct StatLabel: View {
    let title: String
    let value: String

    var body: some View {
        Text("\(title) ")
            .foregroundStyle(.secondary)
        + Text(value)
            .fontWeight(.semibold)
        + Text(" km  ")
            .foregroundStyle(.secondary)
    }
}

#Preview {
    StatisticsView(tracks: Track.sampleTracks)
        .padding()
        .background(Color(.systemGroupedBackground))
}
