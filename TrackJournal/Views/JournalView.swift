// Main "Journal" tab — statistics header + 5-column grid of track thumbnails.

import SwiftUI

struct JournalView: View {
    let tracks: [Track]

    private let palette: [Color] = [
        .red, .orange, .yellow, .green, .mint, .teal, .blue, .indigo, .purple, .pink,
    ]

    private let columns: [GridItem] = Array(
        repeating: GridItem(.flexible(), spacing: 6),
        count: 5
    )

    var body: some View {
        ScrollView {
            StatisticsView(tracks: tracks)

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(tracks.enumerated()), id: \.element.id) { index, track in
                    TrackThumbnail(
                        coordinates: track.coordinates,
                        color: palette[index % palette.count]
                    )
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)
            .padding(.bottom, 20)
        }
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    JournalView(tracks: Track.sampleTracks)
}
