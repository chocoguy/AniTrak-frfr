import SwiftUI
import SwiftData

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

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Anime.self, TrackedAnime.self,
        configurations: config
    )
    let context = container.mainContext

    let anime = Anime(
        dbAnimeId: 1,
        title: "Mahou Shoujo Madoka★Magica",
        shownTitle: "Mahou Shoujo Madoka★Magica",
        year: 2011,
        episodes: 12,
        createdLocally: false,
        season: "winter",
        poster: "https://cdn.myanimelist.net/images/anime/11/55225l.jpg"
    )
    context.insert(anime)

    let trackedAnime = TrackedAnime(
        anime: anime,
        statusName: "watching",
        episodesWatched: 8,
        startedWatching: Date(yyyyMMdd: "2026-06-16"),
        lastWatched: Date(yyyyMMdd: "2026-06-25"),
        yourScore: 9.5
    )
    context.insert(trackedAnime)

    return NavigationStack {
        WatchAnimeDetailsView(trackedAnime: trackedAnime)
    }
    .modelContainer(container)
}
