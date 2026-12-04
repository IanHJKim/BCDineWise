//
//  WatchlistView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import SwiftData

struct WatchlistView: View {
    @Query private var watchedDishes: [WatchedDish]
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = WatchlistViewModel()

    var body: some View {
        NavigationStack {
            List {
                ForEach(watchedDishes) { dish in
                    NavigationLink {
                        WatchedDishView(dish: dish, occurrences: viewModel.occurrences(of: dish))
                    } label: {
                        VStack(alignment: .leading) {
                            Text(dish.dishName)
                                .font(.title3)
                            Text(viewModel.daysText(for: dish))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            deleteData(dish)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Watchlist")
            .overlay {
                if watchedDishes.isEmpty {
                    Text("Tap \"Watchlist\" on any dish to get a heads-up when it's served.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding()
                }
            }
            .task {
                await viewModel.getData()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Test Alert", systemImage: "bell.badge") {
                        Task {
                            await viewModel.sendTestAlert()
                        }
                    }
                }
            }
        }
    }

    func deleteData(_ dish: WatchedDish) {
        modelContext.delete(dish)
        do {
            try modelContext.save()
        } catch {
            print("😡 ERROR: Could not save after deleting \(dish.dishName). \(error.localizedDescription)")
        }
    }
}

#Preview {
    WatchlistView()
        .modelContainer(WatchedDish.preview)
}
