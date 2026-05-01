// Root view with TabView containing four tabs.

import SwiftUI

struct ContentView: View {
    @State private var tracks: [Track] = Track.sampleTracks

    var body: some View {
        TabView {
            JournalView(tracks: tracks)
                .tabItem {
                    Label("历史", systemImage: "clock.arrow.circlepath")
                }

            Text("记录")
                .font(.title)
                .foregroundStyle(.secondary)
                .tabItem {
                    Label("记录", systemImage: "location.fill")
                }

            Text("热力图")
                .font(.title)
                .foregroundStyle(.secondary)
                .tabItem {
                    Label("热力图", systemImage: "map.fill")
                }

            Text("设置")
                .font(.title)
                .foregroundStyle(.secondary)
                .tabItem {
                    Label("设置", systemImage: "gear")
                }
        }
    }
}

#Preview {
    ContentView()
}
