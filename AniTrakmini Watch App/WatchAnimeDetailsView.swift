import SwiftUI

struct WatchAnimeDetailsView: View {

    let trackedAnime: TrackedAnime

    private var anime: Anime? { trackedAnime.anime }

    private var seasonText: String {
        guard let anime else {
            return "Unknown"
        }
        return "\(prettify(anime.seasonName)) \(anime.year.formatted(.number.grouping(.never)))"
    }

    private var scoreText: String {
        if let score = trackedAnime.yourScore {
            return String(format: "%.1f", score)
        } else {
            return "—"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                poster
                    .frame(width: 100, height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .frame(maxWidth: .infinity)

                Text(trackedAnime.displayTitle)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)

                Text(seasonText)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Divider()

                detailRow(label: "Started Watching", value: formattedDate(trackedAnime.startedWatching))

                detailRow(label: "Last Watched", value: formattedDate(trackedAnime.lastWatched))

                detailRow(label: "Score", value: scoreText)
            }
        }
        .navigationTitle("Details")
    }

    @ViewBuilder
    private var poster: some View {
        if let posterString = anime?.poster, let url = URL(string: posterString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    placeholderImage
                case .empty:
                    ProgressView()
                @unknown default:
                    placeholderImage
                }
            }
        } else {
            placeholderImage
        }
    }

    private var placeholderImage: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(.gray.opacity(0.3))
            .overlay {
                Image(systemName: "photo")
                    .font(.title)
                    .foregroundStyle(.secondary)
            }
    }

    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.body)
        }
    }

    private func formattedDate(_ date: Date?) -> String {
        if let date {
            return date.formatted(date: .abbreviated, time: .omitted)
        } else {
            return "—"
        }
    }

    private func prettify(_ name: String) -> String {
        name.replacingOccurrences(of: "_", with: " ").capitalized
    }
}
