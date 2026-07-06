//
//  OriginalSource.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class OriginalSource {
    var localOriginalSourceId = UUID()
    var dbOriginalSourceId: Int?
    var name: String
    
    @Relationship(inverse: \Anime.originalSource)
    var animes: [Anime] = []
        
    init(localOriginalSourceId: UUID = UUID(), dbOriginalSourceId: Int? = nil, name: String, animes: [Anime]) {
        self.localOriginalSourceId = localOriginalSourceId
        self.dbOriginalSourceId = dbOriginalSourceId
        self.name = name
        self.animes = animes
    }
    
    static func findOrCreate(name: String, in context: ModelContext) -> OriginalSource {
            let descriptor = FetchDescriptor<OriginalSource>(
                predicate: #Predicate { $0.name == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                return existing
            } else {
                let newType = OriginalSource(name: name, animes: [])
                context.insert(newType)
                return newType
            }
        }
    
}
