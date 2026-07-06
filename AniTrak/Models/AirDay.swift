//
//  AirDay.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/3/26.
//


import SwiftData
import Foundation

@Model
final class AirDay {
    var localAirDayId = UUID()
    var dbAirDayId: Int?
    var name: String
    
    @Relationship(inverse: \Anime.airDay)
    var animes: [Anime] = []
    
    init(localAirDayId: UUID = UUID(), dbAirDayId: Int? = nil, name: String, animes: [Anime]) {
        self.localAirDayId = localAirDayId
        self.dbAirDayId = dbAirDayId
        self.name = name
        self.animes = animes
    }
    
    static func findOrCreate(name: String, in context: ModelContext) -> AirDay {
            let descriptor = FetchDescriptor<AirDay>(
                predicate: #Predicate { $0.name == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                return existing
            } else {
                let newType = AirDay(name: name, animes: [])
                context.insert(newType)
                return newType
            }
        }
}
