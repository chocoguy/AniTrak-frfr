//
//  AddAnimeSheet.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI
import SwiftData

enum AddTrackedAnimeMode {
    case onlineSearch
    case manualEntry
}

struct AddAnimeSheet: View {
    
    let addTracking: Bool
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var mode: AddTrackedAnimeMode = .onlineSearch
    @State private var draftAnime: Anime?

 
    

    
    
    
    
    var body: some View {
        NavigationStack {
            
            VStack(spacing: 0) {
                Picker("Add Method", selection: $mode) {
                    Text("Auto").tag(AddTrackedAnimeMode.onlineSearch)
                    Text("Manual").tag(AddTrackedAnimeMode.manualEntry)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top)
                
                Divider().padding(.top, 8)
                
                Group {
                    switch mode {
                        
                    case .onlineSearch:
                        MalAnimeEntryView(addTracking: addTracking) {
                                                    dismiss()                    // Just dismiss when done
                                                }
                    case .manualEntry:
                        if let draft = draftAnime {
                                                    LocalAnimeEntryView(
                                                        anime: draft,
                                                        addTracking: addTracking
                                                    ) {
                                                        dismiss()
                                                    }
                                                }
                    }
                    
                }
                .navigationTitle(addTracking ? "Add Tracked Anime" : "Add New Anime")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                    
//                    ToolbarItem(placement: .confirmationAction) {
//                        Button("Save") {
//                            saveAnime()
//                        }
//                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
//                    }
                }
            }
            
        }
        
        
      
        
    }
    
    
    private func makeDraftAnime() -> Anime {
            let season = Season.findOrCreate(name: "unknown", in: context)
            let mediaType = MediaType.findOrCreate(name: "unknown", in: context)
            let source = OriginalSource.findOrCreate(name: "other", in: context)
            let airDay = AirDay.findOrCreate(name: "unknown", in: context)
            
            return Anime(
                dbAnimeId: Int.random(in: 1_000_000...9_999_999),
                title: "",
                shownTitle: "",
                year: Calendar.current.component(.year, from: Date()),
                episodes: 0,
                createdLocally: true,
                season: season,
                mediaType: mediaType,
                originalSource: source,
                airDay: airDay,
                pullCount: 0,
                added: Date()
            )
        }
    
    
//    private func createTrackedAnime(from anime: Anime) {
//            // Your logic here using the models you already have
//            let status = watchStatus ?? WatchStatus.findOrCreate(name: "plan_to_watch", in: context)
//            
//            let tracked = TrackedAnime(
//                anime: anime,
//                watchStatus: status,
//                episodesWatched: episodesWatched,
//                isDeleted: false
//            )
//            
//            context.insert(tracked)
//            try? context.save()
//            dismiss()
//        }
//    
//    
//    private func saveAnime() {
//        // Resolve relationships using findOrCreate
//        let season = Season.findOrCreate(name: selectedSeasonName, in: context)
//        let mediaType = MediaType.findOrCreate(name: selectedMediaTypeName, in: context)
//        let originalSource = OriginalSource.findOrCreate(name: selectedOriginalSourceName, in: context)
//        //let airDay = selectedAirDayName.map { AirDay.findOrCreate(name: $0, in: context) } Handling if Nullable
//        let airDay = AirDay.findOrCreate(name: selectedAirDayName, in: context)
//        
//        // Create local ID for dbAnimeId (negative number = locally created)
//        let localDbId = Int(-Date().timeIntervalSince1970)
//        
//        let newAnime = Anime(
//            localAnimeId: UUID(),
//            dbAnimeId: 0,
//            malAnimeId: 0,           // 0 = not from MyAnimeList
//            title: title.trimmingCharacters(in: .whitespaces),
//            shownTitle: title.trimmingCharacters(in: .whitespaces),
//            year: year,
//            episodes: episodes,
//            createdLocally: true,
//            season: season,
//            mediaType: mediaType,
//            originalSource: originalSource,
//            airDay: airDay,
//            pullCount: 0,
//            added: Date()
//        )
//        
//        context.insert(newAnime)
//        
//        do {
//            try context.save()
//            dismiss()
//        } catch {
//            print("Failed to save new anime: \(error)")
//        }
//    }
    
    
}
