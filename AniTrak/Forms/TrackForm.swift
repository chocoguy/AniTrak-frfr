//
//  TrackForm.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData
import Toasts

struct TrackForm: View {
    
    @Environment(\.presentToast) var presentToast
    @Query private var allTracked: [TrackedAnime]
    @State private var searchText = ""
    @State private var sortOption: TrackedSortOption = .lastWatched
    @State private var addSheetShown: Bool = false

    private var visibleTracked: [TrackedAnime] {
        let filteredByStatus = allTracked.filter { tracked in
            let status = tracked.watchStatus.name.lowercased()
            return status != "completed" && status != "dropped"
        }

        let searched = searchText.isEmpty
            ? filteredByStatus
            : filteredByStatus.filter { tracked in
                let shownTitle = tracked.anime.shownTitle
                let title = tracked.anime.title
                return shownTitle.localizedCaseInsensitiveContains(searchText) ||
                       title.localizedCaseInsensitiveContains(searchText)
            }

        // Apply sorting
        return searched.sorted { first, second in
            switch sortOption {
            case .lastWatched:
                return (first.lastWatched ?? .distantPast) > (second.lastWatched ?? .distantPast)
            case .shownTitle:
                return first.anime.shownTitle < second.anime.shownTitle
            case .progress:
                return (first.progress ?? 0) > (second.progress ?? 0)
            case .episodesWatched:
                return first.episodesWatched > second.episodesWatched
            }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if visibleTracked.isEmpty {
                    ContentUnavailableView(
                        searchText.isEmpty ? "No Tracked Anime" : "No Results",
                        systemImage: searchText.isEmpty ? "list.bullet" : "magnifyingglass",
                        description: Text(searchText.isEmpty
                            ? "Start tracking anime by tapping the + button."
                            : "Try a different search term.")
                    )
                } else {
                    List(visibleTracked) { tracked in
                        NavigationLink(value: tracked) {
                            TrackedAnimeListRow(currentTrackedAnime: tracked)
                        }
                        .swipeActions(edge: .leading){
                            Button {
                                IncrementEpisode()
                            } label: {
                                Label("Increment", systemImage: "plus.circle.fill")
                            }
                        }
                        .swipeActions(edge: .trailing){
                            Button {
                                IncrementEpisode()
                            } label: {
                                Label("Increment", systemImage: "plus.circle.fill")
                            }
                        }
                    }
                    .navigationDestination(for: TrackedAnime.self) { tracked in
                        EditTrackedAnimeForm(currentTrackedAnime: tracked)
                    }
                    .listStyle(.plain)
                }
            }
            .contentMargins(.bottom, 30, for: .scrollContent)
            .searchable(text: $searchText, prompt: "Search")
            .toolbar {

                ToolbarItem(placement: .title) {
                    HStack {
                        Text("Track").bold().fixedSize()
                        Spacer()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $sortOption) {
                            Label("Recently Watched", systemImage: "clock").tag(TrackedSortOption.lastWatched)
                            Label("Title (A–Z)", systemImage: "textformat.abc").tag(TrackedSortOption.shownTitle)
                            Label("Progress", systemImage: "percent").tag(TrackedSortOption.progress)
                            Label("Episodes Watched", systemImage: "play.rectangle").tag(TrackedSortOption.episodesWatched)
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
                AddAnimeSheet(addTracking: true).presentationDetents([.medium, .large])
            }
        }
    }
    
    func IncrementEpisode() {
        let toast = ToastValue(icon: Image(systemName: "checkmark.circle.fill"), message: "Episode Incremented")
        presentToast(toast)
    }

    enum TrackedSortOption: String, CaseIterable, Identifiable {
        case lastWatched = "Recently Watched"
        case shownTitle = "Title"
        case progress = "Progress"
        case episodesWatched = "Episodes Watched"

        var id: String { rawValue }
    }

}
