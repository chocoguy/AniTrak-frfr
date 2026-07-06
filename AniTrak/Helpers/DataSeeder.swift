//
//  DataSeeder.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//

import SwiftData
import Foundation

actor DataSeeder {
    static let shared = DataSeeder()
    
    private let seededKey = "hasSeededInitialData"
    
    /// Call this on app launch. It only seeds if the database is empty.
    func seedIfNeeded(context: ModelContext) async throws {
        // Check if we already have lookup data
        let descriptor = FetchDescriptor<WatchStatus>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        
        guard existingCount == 0 else {
            print("🦫 Data already seeded. Skipping import.")
            return
        }
        
        print("🌱 First launch detected. Importing seed data...")
        
        try await importAllSeedData(context: context)
        
        // Optional: mark as seeded (belt + suspenders)
        UserDefaults.standard.set(true, forKey: seededKey)
        
        print("🐿️ Seed data import completed successfully.")
    }
    
    private func importAllSeedData(context: ModelContext) async throws {
        // 1. Import lookup tables first (order matters for relationships)
        try importLookupTable(from: "AniTrakAirDay", context: context) { (seed: AirDaySeed) in
            _ = AirDay.findOrCreate(name: seed.name, in: context)
        }
        
        try importLookupTable(from: "AniTrakMediaType", context: context) { (seed: MediaTypeSeed) in
            _ = MediaType.findOrCreate(name: seed.name, in: context)
        }
        
        try importLookupTable(from: "AniTrakSeason", context: context) { (seed: SeasonSeed) in
            _ = Season.findOrCreate(name: seed.name, in: context)
        }
        
        try importLookupTable(from: "AniTrakOriginalSource", context: context) { (seed: OriginalSourceSeed) in
            _ = OriginalSource.findOrCreate(name: seed.name, in: context)
        }
        
        try importLookupTable(from: "AniTrakTag", context: context) { (seed: TagSeed) in
            _ = Tag.findOrCreate(name: seed.name, in: context)
        }
        
        try importLookupTable(from: "AniTrakWatchStatus", context: context) { (seed: WatchStatusSeed) in
            _ = WatchStatus.findOrCreate(name: seed.name, in: context)
        }
        
        try importLookupTable(from: "AniTrakStudio", context: context) { (seed: StudioSeed) in
            _ = Studio.findOrCreate(name: seed.name, in: context)
        }
        
        // 2. Import Anime (uses the *Key fields)
        try await importAnimes(context: context)
        
        // 3. Import TrackedAnime
        try await importTrackedAnimes(context: context)
        
        try context.save()
    }
    
    // MARK: - Generic Lookup Importer
    private func importLookupTable<T: Decodable>(
        from filename: String,
        context: ModelContext,
        handler: (T) -> Void
    ) throws {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json") else {
            print("Could not find \(filename).json in bundle")
            return
        }
        
        let data = try Data(contentsOf: url)
        let seeds = try JSONDecoder().decode([T].self, from: data)
        
        for seed in seeds {
            handler(seed)
        }
        print("   Imported \(seeds.count) records from \(filename).json")
    }
    
    // MARK: - Anime Importer
    private func importAnimes(context: ModelContext) async throws {
        guard let url = Bundle.main.url(forResource: "AniTrakAnime", withExtension: "json") else {
            print("⚠️ AniTrakAnime.json not found")
            return
        }
        
        let data = try Data(contentsOf: url)
        let decoder = makeDateDecoder()
        let animeSeeds = try decoder.decode([AnimeSeed].self, from: data)
        
        for seed in animeSeeds {
            // Resolve relationships using findOrCreate
            let season = Season.findOrCreate(name: seed.seasonKey, in: context)
            let mediaType = MediaType.findOrCreate(name: seed.mediaTypeKey, in: context)
            let originalSource = OriginalSource.findOrCreate(name: seed.originalSourceKey, in: context)
            let airDay = AirDay.findOrCreate(name: seed.airDayKey, in: context)
            
            
            
            
            // Create the Anime
            let anime = Anime(
                localAnimeId: seed.localAnimeId,
                dbAnimeId: seed.dbAnimeId,
                malAnimeId: seed.malAnimeId,
                title: seed.title,
                shownTitle: seed.title,
                year: seed.year,
                episodes: seed.episodes,
                createdLocally: false, //Lies
                season: season,
                mediaType: mediaType,
                originalSource: originalSource,
                airDay: airDay,
                pullCount: 0,
                added: Date()
            )
            
            // Optional fields
            anime.titleShort = seed.titleShort
            anime.titleRomanized = seed.titleRomanized
            anime.titleKana = seed.titleKana
            anime.onAir = seed.onAir
            anime.offAir = seed.offAir
            anime.synopsis = seed.synopsis
            anime.reception = seed.reception
            anime.malScore = seed.malScore
            anime.malRank = seed.malRank
            anime.malWatching = seed.malWatching
            anime.malCompleted = seed.malCompleted
            anime.malOnHold = seed.malOnHold
            anime.malDropped = seed.malDropped
            anime.malPlanToWatch = seed.malPlanToWatch
            anime.poster = seed.poster
            anime.episodeTime = seed.episodeTime
            anime.lastSynced = seed.lastSynced
            anime.pullCount = seed.pullCount
            anime.lastModified = seed.lastModified
            
            for tagName in seed.tagKeys ?? [] {
                let tag = Tag.findOrCreate(name: tagName, in: context)
                anime.tags?.append(tag)
            }
            
            for studioName in seed.studioKeys ?? [] {
                let studio = Studio.findOrCreate(name: studioName, in: context)
                anime.studios?.append(studio)
            }
            
            
            context.insert(anime)
        }
        
        print("   Imported \(animeSeeds.count) anime titles")
    }
    
    // MARK: - TrackedAnime Importer
    private func importTrackedAnimes(context: ModelContext) async throws {
        guard let url = Bundle.main.url(forResource: "AniTrakTrackedAnime", withExtension: "json") else {
            print("⚠️ AniTrakTrackedAnime.json not found")
            return
        }
        
        let data = try Data(contentsOf: url)
        let decoder = makeDateDecoder()
        let trackedSeeds = try decoder.decode([TrackedAnimeSeed].self, from: data)
        
        let allAnimes = try context.fetch(FetchDescriptor<Anime>())

        for seed in trackedSeeds {
            guard let anime = allAnimes.first(where: { $0.title == seed.animeKey }) else {
                print("⚠️ Could not find anime with title: \(seed.animeKey)")
                continue
            }
            
            let watchStatus = WatchStatus.findOrCreate(name: seed.watchStatusKey, in: context)
            
            let tracked = TrackedAnime(
                anime: anime,
                watchStatus: watchStatus,
                episodesWatched: seed.episodesWatched ?? 0,
                startedWatching: seed.startedWatching,
                stoppedWatching: seed.stoppedWatching,
                lastWatched: seed.lastWatched,
                isDeleted: false,
                progress: seed.progress,
                timeWatched: seed.timeWatched
            )
            
            context.insert(tracked)
        }
        
        print("   Imported \(trackedSeeds.count) tracked anime entries")
    }
    
    private func makeDateDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateStr = try container.decode(String.self)
            
            if let date = formatter.date(from: dateStr) {
                return date
            }
            // Fallback to ISO8601
            let iso = ISO8601DateFormatter()
            if let date = iso.date(from: dateStr) {
                return date
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(dateStr)")
        }
        return decoder
    }
}
