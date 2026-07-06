//
//  AniTrakApp.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/2/26.
//

import SwiftUI
import SwiftData
import Toasts



@main
struct AniTrakApp: App {
    
    let container: ModelContainer
    
    
    init() {
            do {
                let container = try ModelContainer(for:
                    Anime.self,
                    TrackedAnime.self,
                    WatchStatus.self,
                    Season.self,
                    MediaType.self,
                    OriginalSource.self,
                    AirDay.self,
                    Tag.self,
                    Studio.self
                )
                self.container = container

                // Seed data on first launch
                Task {
                    do {
                        let context = ModelContext(container)
                        try await DataSeeder.shared.seedIfNeeded(context: context)
                    } catch {
                        print("Failed to seed data: \(error)")
                    }
                }
            } catch {
                fatalError("Failed to create ModelContainer: \(error)")
            }
        }
    
    var body: some Scene {
        WindowGroup {
            ContentView().modelContainer(container).installToast(position: .top)
        }
    }
    
    
    
}
