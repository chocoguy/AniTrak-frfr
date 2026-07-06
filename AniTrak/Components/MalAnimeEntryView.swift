//
//  MalAnimeEntryView.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/5/26.
//

import SwiftUI
import SwiftData

struct MalAnimeEntryView: View {
    
    @Environment(\.modelContext) private var context
    
    
    let addTracking: Bool
        let onComplete: () -> Void
        
        @State private var searchText = ""
        @State private var animes: [Anime] = []
    
    
    
    var body: some View {
        List(animes) { anime in
                    Button {
                        selectAnime(anime)           // ← Add logic happens here
                    } label: {
                        VStack(alignment: .leading) {
                            Text(anime.title)
                            Text("\(anime.year) • \(anime.episodes) eps")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Search anime...")
                .onChange(of: searchText) { _, newValue in
                    performSearch(query: newValue)
                }
                .onAppear {
                    performSearch(query: "")
                }
    }
    
    
    private func selectAnime(_ anime: Anime) {
            if addTracking {
                createTrackedRecord(for: anime)
            }
            onComplete()
        }
        
        private func createTrackedRecord(for anime: Anime) {
            let status = WatchStatus.findOrCreate(name: "plan_to_watch", in: context)
            
            let tracked = TrackedAnime(
                anime: anime,
                watchStatus: status,
                episodesWatched: 0,
                isDeleted: false
            )
            
            context.insert(tracked)
            try? context.save()
        }
        
        private func performSearch(query: String) {
            let descriptor = FetchDescriptor<Anime>(
                predicate: query.isEmpty ? nil : #Predicate {
                    $0.title.localizedStandardContains(query)
                },
                sortBy: [SortDescriptor(\.title)]
            )
            animes = (try? context.fetch(descriptor)) ?? []
        }
    
    
}


