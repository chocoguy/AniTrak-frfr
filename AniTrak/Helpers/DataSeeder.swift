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



    func seedIfNeeded(context: ModelContext) async throws {
        let descriptor = FetchDescriptor<Anime>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0

        guard existingCount == 0 else {
            print("🌳 Data already present. Skipping import....")
            return
        }

        let kvStore = NSUbiquitousKeyValueStore.default
        kvStore.synchronize()
        guard !kvStore.bool(forKey: "hasSeedCloudData") else {
            print("❓❗️ Another device already seeded. Waiting for sync instead....")
            return
        }
        
        

        print("🌱 First launch detected. Importing seed data....")
        

        try await importAllSeedData(context: context)

        kvStore.set(true, forKey: "hasSeedCloudData")
        kvStore.synchronize()

        print("🐿️ Seed data import completed successfully.")
    }

    private func importAllSeedData(context: ModelContext) async throws {
        try await importAnimes(context: context)
        try await importTrackedAnimes(context: context)
        try context.save()
    }

    
    private func importAnimes(context: ModelContext) async throws {
        guard let url = Bundle.main.url(forResource: "AniTrakAnime", withExtension: "json") else {
            print("⚠️ AniTrakAnime.json not found")
            return
        }

        let data = try Data(contentsOf: url)
        let decoder = makeDateDecoder()
        let animeSeeds = try decoder.decode([AnimeSeed].self, from: data)

        for seed in animeSeeds {
            let anime = Anime(
                localAnimeId: seed.localAnimeId,
                dbAnimeId: seed.dbAnimeId,
                malAnimeId: seed.malAnimeId,
                title: seed.title,
                shownTitle: seed.title,
                year: seed.year,
                episodes: seed.episodes,
                createdLocally: false, //Stop Lying!
                season: seed.seasonKey,
                mediaType: seed.mediaTypeKey,
                originalSource: seed.originalSourceKey,
                airDay: seed.airDayKey,
                tags: seed.tagKeys ?? [],
                studios: seed.studioKeys ?? []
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

            context.insert(anime)
        }

        print("   Imported \(animeSeeds.count) anime titles")
    }

    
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

            let tracked = TrackedAnime(
                localTrackedAnimeId: seed.localTrackedAnimeId,
                anime: anime,
                statusName: seed.watchStatusKey,
                episodesWatched: seed.episodesWatched ?? 0,
                startedWatching: seed.startedWatching,
                stoppedWatching: seed.stoppedWatching,
                lastWatched: seed.lastWatched,
                lastModified: seed.lastModified,
                isDeleted: seed.isDeleted,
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
            let iso = ISO8601DateFormatter()
            if let date = iso.date(from: dateStr) {
                return date
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(dateStr)")
        }
        return decoder
    }
}
