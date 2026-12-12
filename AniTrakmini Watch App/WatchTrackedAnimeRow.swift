import SwiftUI

struct WatchTrackedAnimeRow: View {

    let trackedAnime: TrackedAnime
    let onIncrement: () -> Void
    let onShowDetails: () -> Void

    private var episodeText: String {
        if trackedAnime.episodesTotal > 0 {
            return "EP \(trackedAnime.episodesWatched)/\(trackedAnime.episodesTotal)"
        } else {
            return "EP \(trackedAnime.episodesWatched)"
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(trackedAnime.displayTitle)
                    .font(.headline)
                    .lineLimit(2)

                Text(episodeText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onIncrement) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
            }
            .buttonStyle(.plain)
            .disabled(!trackedAnime.canIncrementEpisode)
            .opacity(trackedAnime.canIncrementEpisode ? 1 : 0.3)

            Button(action: onShowDetails) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}
