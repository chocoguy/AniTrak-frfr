//
//  Season.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class Season {
    var localSeasonId = UUID()
    var dbSeasonId: Int?
    var name: String
    
    //1 season many anime
    @Relationship(inverse: \Anime.season)
    var animes: [Anime] = []
    
    init(localSeasonId: UUID = UUID(), dbSeasonId: Int? = nil, name: String, animes: [Anime]) {
        self.localSeasonId = localSeasonId
        self.dbSeasonId = dbSeasonId
        self.name = name
        self.animes = animes
    }
    
    static func findOrCreate(name: String, in context: ModelContext) -> Season {
            let descriptor = FetchDescriptor<Season>(
                predicate: #Predicate { $0.name == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                return existing
            } else {
                let newType = Season(name: name, animes: [])
                context.insert(newType)
                return newType
            }
        }
    
}
