//
//  Studio.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class Studio {
    var localStudioId = UUID()
    var dbStudioId: Int?
    var name: String
    
    //Many Studios <-> many Animes
    @Relationship(inverse: \Anime.studios)
    var animes: [Anime] = []
    
    init(localStudioId: UUID = UUID(), dbStudioId: Int? = nil, name: String, animes: [Anime]) {
        self.localStudioId = localStudioId
        self.dbStudioId = dbStudioId
        self.name = name
        self.animes = animes
    }
    
    static func findOrCreate(name: String, in context: ModelContext) -> Studio {
            let descriptor = FetchDescriptor<Studio>(
                predicate: #Predicate { $0.name == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                return existing
            } else {
                let newType = Studio(name: name, animes: [])
                context.insert(newType)
                return newType
            }
        }
    
}
