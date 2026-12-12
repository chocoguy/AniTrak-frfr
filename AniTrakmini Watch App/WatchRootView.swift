import SwiftUI
import SwiftData

struct WatchRootView: View {

    @Environment(\.modelContext) private var context
    @Query private var allTracked: [TrackedAnime]
    @State private var statusFilter: TrackedStatusFilter = .active
    @State private var selectedTracked: TrackedAnime?

    private var visibleTracked: [TrackedAnime] {
        let filteredTracked = allTracked.filter { tracked in
            !tracked.isDeleted && statusFilter.includes(tracked.statusName.lowercased())
        }

        return filteredTracked.sorted { first, second in
            (first.lastWatched ?? .distantPast) > (second.lastWatched ?? .distantPast)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    filterButtons
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }

                Section {
                    if visibleTracked.isEmpty {
                        emptyStateView
                            .listRowBackground(Color.clear)
                    } else {
                        ForEach(visibleTracked) { tracked in
                            WatchTrackedAnimeRow(
                                trackedAnime: tracked,
                                onIncrement: {
                                    incrementEpisode(tracked)
                                },
                                onShowDetails: {
                                    selectedTracked = tracked
                                }
                            )
                        }
                    }
                }
            }
            .navigationTitle("Track")
            .navigationDestination(item: $selectedTracked) { tracked in
                WatchAnimeDetailsView(trackedAnime: tracked)
            }
        }
    }

    private var filterButtons: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(TrackedStatusFilter.allCases) { filter in
                    Button {
                        statusFilter = filter
                    } label: {
                        Label(filter.rawValue, systemImage: filter.systemImage)
                            .labelStyle(.titleAndIcon)
                            .font(.caption2)
                            .foregroundStyle(statusFilter == filter ? Color.black : Color.primary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                statusFilter == filter ? Color.accentColor : Color.gray.opacity(0.3),
                                in: Capsule()
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        if statusFilter == .active || statusFilter == .all {
            ContentUnavailableView(
                "No Tracked Anime",
                systemImage: "list.bullet",
                description: Text("Add anime from your iPhone.")
            )
        } else {
            ContentUnavailableView(
                "No \(statusFilter.rawValue) Anime",
                systemImage: statusFilter.systemImage,
                description: Text("Nothing matches this filter.")
            )
        }
    }

    private func incrementEpisode(_ tracked: TrackedAnime) {
        tracked.incrementEpisode()
        try? context.save()
        Haptics.success()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Anime.self, TrackedAnime.self,
        configurations: config
    )
    let context = container.mainContext

    let firstAnime = Anime(
        dbAnimeId: 1,
        title: "Mahou Shoujo Madoka★Magica",
        shownTitle: "Mahou Shoujo Madoka★Magica",
        year: 2011,
        episodes: 12,
        createdLocally: false,
        season: "winter",
        poster: "https://cdn.myanimelist.net/images/anime/11/55225l.jpg"
    )
    context.insert(firstAnime)

    let secondAnime = Anime(
        dbAnimeId: 2,
        title: "One Piece",
        shownTitle: "One Piece",
        year: 1999,
        episodes: 0,
        createdLocally: false,
        season: "fall"
    )
    context.insert(secondAnime)

    context.insert(TrackedAnime(
        anime: firstAnime,
        statusName: "watching",
        episodesWatched: 8,
        startedWatching: Date(yyyyMMdd: "2026-06-16"),
        lastWatched: Date(yyyyMMdd: "2026-06-25"),
        yourScore: 9.5
    ))

    context.insert(TrackedAnime(
        anime: secondAnime,
        statusName: "watching",
        episodesWatched: 1071,
        lastWatched: Date(yyyyMMdd: "2026-06-20")
    ))

    return WatchRootView()
        .modelContainer(container)
}
