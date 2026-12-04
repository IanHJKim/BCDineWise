//
//  WatchedDishView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import SwiftData

struct WatchedDishView: View {
    let dish: WatchedDish
    let occurrences: [MenuItem]

    var dates: [String] {
        var result: [String] = []
        for item in occurrences {
            if !result.contains(item.Serve_Date) {
                result.append(item.Serve_Date)
            }
        }
        return result
    }

    var body: some View {
        List {
            ForEach(dates, id: \.self) { date in
                let servings = occurrences.filter { $0.Serve_Date == date }
                VStack(alignment: .leading) {
                    Text(servings.first?.serveDay?.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) ?? date)
                        .font(.headline)
                    ForEach(servings) { item in
                        Text("\(item.Location_Name) · \(item.meal.rawValue)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(dish.dishName)
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if occurrences.isEmpty {
                Text("BC hasn't put \(dish.dishName) on any menu this week.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding()
            }
        }
    }
}

#Preview {
    NavigationStack {
        WatchedDishView(dish: WatchedDish(recipeNumber: "333110", dishName: "Bao Bun Station"), occurrences: [MenuItem.preview])
    }
    .modelContainer(WatchedDish.preview)
}
