//
//  AniTrakminiApp.swift
//  AniTrakmini Watch App
//
//  Created by Edgar Zarco on 12/12/26.
//

import SwiftUI
import SwiftData

@main
struct AniTrakWatchApp: App {
    let container: ModelContainer = {
        let config = ModelConfiguration(
            cloudKitDatabase: .private("iCloud.com.vanillacoffeesoft.AniTrak")
        )
        return try! ModelContainer(for: Anime.self, TrackedAnime.self,
                                   configurations: config)
    }()

    var body: some Scene {
        WindowGroup { WatchRootView() }
            .modelContainer(container)
    }
}
