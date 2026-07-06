//
//  Tag.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class Tag {
    var localTagId = UUID()
    var dbTagId: Int?
    var name: String
    
    //Many Tags <-> many Animes
    @Relationship(inverse: \Anime.tags)
    var animes: [Anime] = []
    

    init(localTagId: UUID = UUID(), dbTagId: Int? = nil, name: String, animes: [Anime]) {
        self.localTagId = localTagId
        self.dbTagId = dbTagId
        self.name = name
        self.animes = animes
    }
    
    static func findOrCreate(name: String, in context: ModelContext) -> Tag {
            let descriptor = FetchDescriptor<Tag>(
                predicate: #Predicate { $0.name == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                return existing
            } else {
                let newType = Tag(name: name, animes: [])
                context.insert(newType)
                return newType
            }
        }
    
}
