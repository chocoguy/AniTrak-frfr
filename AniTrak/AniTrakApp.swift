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
                let schema = Schema([Anime.self, TrackedAnime.self])
                let configuration = ModelConfiguration(
                    "AnimeCloud",
                    schema: schema,
                    cloudKitDatabase: .private("iCloud.com.vanillacoffeesoft.AniTrak")
                )
                let container = try ModelContainer(for: schema, configurations: [configuration])
                self.container = container

                Task {
                    do {
                        let context = ModelContext(container)
                        //It's quite buggy, don't use it
                        //try await DataSeeder.shared.seedIfNeeded(context: context)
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
