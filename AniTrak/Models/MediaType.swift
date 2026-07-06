//
//  MediaType.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class MediaType{
    var localMediaTypeId = UUID()
    var dbMediaTypeId: Int?
    var name: String
    
    
    @Relationship(inverse: \Anime.mediaType)
    var animes: [Anime] = []
    
    
    init(localMediaTypeId: UUID = UUID(), dbMediaTypeId: Int? = nil, name: String, animes: [Anime]) {
        self.localMediaTypeId = localMediaTypeId
        self.dbMediaTypeId = dbMediaTypeId
        self.name = name
        self.animes = animes
    }
    
    
    static func findOrCreate(name: String, in context: ModelContext) -> MediaType {
            let descriptor = FetchDescriptor<MediaType>(
                predicate: #Predicate { $0.name == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                return existing
            } else {
                let newType = MediaType(name: name, animes: [])
                context.insert(newType)
                return newType
            }
        }
    
}
