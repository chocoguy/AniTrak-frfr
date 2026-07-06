//
//  WatchStatus.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class WatchStatus {
    var localWatchStatusId = UUID()

    
    
    var name: String
    
    @Relationship(inverse: \TrackedAnime.watchStatus)
    var trackedAnimes: [TrackedAnime] = []
        
    init(localWatchStatusId: UUID = UUID(), name: String, trackedAnimes: [TrackedAnime]) {
        self.localWatchStatusId = localWatchStatusId
        self.name = name
        self.trackedAnimes = trackedAnimes
    }
    
    static func findOrCreate(name: String, in context: ModelContext) -> WatchStatus {
            let descriptor = FetchDescriptor<WatchStatus>(
                predicate: #Predicate { $0.name == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                return existing
            } else {
                let newType = WatchStatus(name: name, trackedAnimes: [])
                context.insert(newType)
                return newType
            }
        }
    
}
