//
//  LocalAnimeEntryView.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/5/26.
//

import SwiftUI
import SwiftData

struct LocalAnimeEntryView: View {
    
    
    @Environment(\.modelContext) private var context
        @Bindable var anime: Anime
        let addTracking: Bool
        let onComplete: () -> Void
    
    var body: some View {
        Form {
                    Section("Basic Information") {
                        TextField("Title", text: $anime.title)
                        TextField("Shown Title", text: $anime.shownTitle)
                        Stepper("Year: \(anime.year)", value: $anime.year, in: 1900...2035)
                        Stepper("Episodes: \(anime.episodes)", value: $anime.episodes, in: 0...500)
                    }
                    
                    // TODO: Add pickers for Season, MediaType, OriginalSource, AirDay here
                    
                    Section {
                        Button(addTracking ? "Save & Start Tracking" : "Save Anime") {
                            saveManualAnime()
                        }
                        .frame(maxWidth: .infinity)
                        .disabled(anime.title.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
    }
    
    private func saveManualAnime() {
            // Insert the new anime if it's not already in the context
            if anime.modelContext == nil {
                context.insert(anime)
            }
            
            if addTracking {
                let status = WatchStatus.findOrCreate(name: "plan_to_watch", in: context)
                let tracked = TrackedAnime(
                    anime: anime,
                    watchStatus: status,
                    episodesWatched: 0,
                    isDeleted: false
                )
                context.insert(tracked)
            }
            
            try? context.save()
            onComplete()
        }
    
}

