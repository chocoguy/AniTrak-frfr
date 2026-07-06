//
//  PhoneNav.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/4/26.
//

import SwiftUI

struct PhoneNav: View {
    var body: some View {
        TabView{
            Tab("Track", systemImage: "pencil.and.list.clipboard"){
                TrackForm()
            }
            
            Tab("Stats", systemImage: "chart.bar.fill"){
                StatsForm()
            }
            
            Tab("Seasonal", systemImage: EvaluateSeasonImage()){
                SeasonalForm()
            }
            
            Tab("Library", systemImage: "books.vertical.fill"){
                LibraryForm()
            }
            
        }
    }
    
    func EvaluateSeasonImage() -> String {
        //snowflake
        //leaf
        //sun.max
        //wind
        
        let currentMonth = Calendar.current.component(.month, from: Date())
        
        switch currentMonth {
        case 1, 2, 3:
            return "snowflake"
        case 4, 5, 6:
            return "leaf"
        case 7, 8, 9:
            return "sun.max"
        case 10, 11, 12:
            return "wind"
        default:
            return "sparkles"
        }
        
    }
    
    
}

#Preview {
    PhoneNav()
}
