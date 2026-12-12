//
//  LibraryForm.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData
import Toasts

struct LibraryForm: View {

    @Environment(\.modelContext) private var context
    @Environment(\.presentToast) var presentToast

    @Query private var allAnime: [Anime]

    @State private var searchText = ""
    @State private var sortOption: LibrarySortOption = .recentlyAdded
    @State private var addSheetShown: Bool = false

    private var visibleAnime: [Anime] {
        let searched = searchText.isEmpty
            ? allAnime
            : allAnime.filter { anime in
                anime.shownTitle.localizedCaseInsensitiveContains(searchText) ||
                anime.title.localizedCaseInsensitiveContains(searchText)
            }

        return searched.sorted { first, second in
            switch sortOption {
            case .recentlyAdded:
                return first.added > second.added
            case .title:
                return first.shownTitle < second.shownTitle
            case .year:
                return first.year > second.year
            }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if visibleAnime.isEmpty {
                    ContentUnavailableView(
                        searchText.isEmpty ? "No Anime in Library" : "No Results",
                        systemImage: searchText.isEmpty ? "books.vertical" : "magnifyingglass",
                        description: Text(searchText.isEmpty
                            ? "Anime you add or import will show up here."
                            : "Try a different search term.")
                    )
                } else {
                    List(visibleAnime) { anime in
                        libraryRow(anime)
                            .swipeActions(edge: .leading) {
                                if !isTracked(anime) {
                                    Button {
                                        startTracking(anime)
                                    } label: {
                                        Label("Track", systemImage: "plus.circle.fill")
                                    }
                                    .tint(.green)
                                }
                            }
                    }
                    .listStyle(.plain)
                }
            }
            .contentMargins(.bottom, 30, for: .scrollContent)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
            .toolbar {

                ToolbarItem(placement: .title) {
                    HStack {
                        Text("Library").bold().fixedSize()
                        Spacer()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $sortOption) {
                            Label("Recently Added", systemImage: "clock").tag(LibrarySortOption.recentlyAdded)
                            Label("Title (A–Z)", systemImage: "textformat.abc").tag(LibrarySortOption.title)
                            Label("Year", systemImage: "calendar").tag(LibrarySortOption.year)
                        }
                    } label: {
                        Label("Sort", systemImage: "arrow.up.arrow.down")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        addSheetShown = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.accentColor)
                }
            }
            .sheet(isPresented: $addSheetShown) {
                AddAnimeSheet(addTracking: false).presentationDetents([.medium, .large])
            }
        }
    }


    private func libraryRow(_ anime: Anime) -> some View {
        HStack(spacing: 12) {
            if let posterString = anime.poster, let url = URL(string: posterString) {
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
                .frame(width: 60, height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                placeholderImage
                    .frame(width: 60, height: 90)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(anime.shownTitle)
                    .font(.headline)
                    .lineLimit(2)

                Text("\(prettify(anime.seasonName)) \(anime.year.formatted(.number.grouping(.never)))")
                    .font(.caption.weight(.semibold))

                Text("\(anime.episodes) eps • \(prettify(anime.mediaTypeName))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 6) {
                    if isTracked(anime) {
                        badge("Tracked", color: .green)
                    }

                    if anime.createdLocally {
                        badge("Local", color: .purple)
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private func badge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private var placeholderImage: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(.quaternary)
            .overlay {
                Image("AniTrakGenericTem")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(.secondary)
            }
    }


    private func isTracked(_ anime: Anime) -> Bool {
        anime.trackedAnimes?.contains { !$0.isDeleted } ?? false
    }

    private func startTracking(_ anime: Anime) {
        guard !isTracked(anime) else { return }

        let tracked = TrackedAnime(anime: anime, statusName: "plan_to_watch")
        context.insert(tracked)

        do {
            try context.save()
            Haptics.success()
            presentToast(ToastValue(
                icon: Image(systemName: "checkmark.circle.fill"),
                message: "Now tracking \(anime.shownTitle)"
            ))
        } catch {
            Haptics.error()
            presentToast(ToastValue(
                icon: Image(systemName: "exclamationmark.triangle.fill"),
                message: "Failed to track \(anime.shownTitle)"
            ))
        }
    }

    private func prettify(_ name: String) -> String {
        name.replacingOccurrences(of: "_", with: " ").capitalized
    }

    enum LibrarySortOption: String, CaseIterable, Identifiable {
        case recentlyAdded = "Recently Added"
        case title = "Title"
        case year = "Year"

        var id: String { rawValue }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Anime.self, TrackedAnime.self,
        configurations: config
    )
    let context = container.mainContext

    let trackedAnime = Anime(
        dbAnimeId: 1,
        malAnimeId: 9756,
        title: "Mahou Shoujo Madoka★Magica",
        shownTitle: "Madoka Magica",
        year: 2011,
        episodes: 12,
        createdLocally: false,
        season: "winter",
        mediaType: "tv",
        originalSource: "original",
        airDay: "friday",
        poster: "https://cdn.myanimelist.net/images/anime/11/55225l.jpg"
    )
    context.insert(trackedAnime)
    context.insert(TrackedAnime(anime: trackedAnime, statusName: "watching", episodesWatched: 8))

    let localAnime = Anime(
        dbAnimeId: -1,
        title: "My Homemade Anime",
        shownTitle: "My Homemade Anime",
        year: 2026,
        episodes: 6,
        createdLocally: true,
        added: Date().addingTimeInterval(-86400)
    )
    context.insert(localAnime)

    return LibraryForm()
        .modelContainer(container)
}
