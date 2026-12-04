//
//  MainTabView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Dining Halls", systemImage: "fork.knife") {
                DiningMapView()
            }
            Tab("Watchlist", systemImage: "bell") {
                WatchlistView()
            }
            Tab("Nutrition", systemImage: "chart.bar") {
                NutritionView()
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                ProfileView()
            }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(WatchedDish.preview)
}
