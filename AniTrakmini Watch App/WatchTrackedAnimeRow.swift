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
        VStack(alignment: .leading, spacing: 6) {
            Text(trackedAnime.displayTitle)
                .font(.headline)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                Text(episodeText)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                incrementButton

                detailsButton
            }
        }
        .padding(.vertical, 4)
    }

    private var incrementButton: some View {
        Button(action: onIncrement) {
            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(.green)
        }
        .buttonStyle(.plain)
        .disabled(!trackedAnime.canIncrementEpisode)
        .opacity(trackedAnime.canIncrementEpisode ? 1 : 0.3)
    }

    private var detailsButton: some View {
        Button(action: onShowDetails) {
            Image(systemName: "questionmark.circle.fill")
                .font(.title2)
                .foregroundStyle(.blue)
        }
        .buttonStyle(.plain)
    }
}
