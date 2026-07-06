//
//  ContentView.swift
//  AniTrak
//
//  Created by Edgar Zarco on 7/2/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        #if os(macOS)
            MacNav()
        #else
            PhoneNav()
        #endif
    }
}

#Preview {
    ContentView()
}
