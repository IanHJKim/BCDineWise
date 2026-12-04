//
//  DishDetailView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import SwiftData
import FirebaseAuth
import FirebaseFirestore

struct DishDetailView: View {
    let item: MenuItem
    @FirestoreQuery(collectionPath: "reviews") private var reviews: [Review]
    @FirestoreQuery(collectionPath: "profiles") private var profiles: [Profile]
    @State private var sheetIsPresented = false
    @Query private var watchedDishes: [WatchedDish]
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = DishDetailViewModel()

    var dishReviews: [Review] {
        return reviews.filter { $0.recipeNumber == item.Recipe_Number }
    }

    var photoReviews: [Review] {
        return dishReviews.filter { !$0.imageURL.isEmpty }
    }

    var isWatched: Bool {
        return watchedDishes.contains { $0.recipeNumber == item.Recipe_Number }
    }

    var body: some View {
        List {
            VStack(alignment: .leading) {
                if photoReviews.isEmpty {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.gray.opacity(0.2))
                        .frame(height: 200)
                        .overlay {
                            Text("No image available")
                                .foregroundStyle(.secondary)
                        }
                } else {
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(photoReviews) { review in
                                AsyncImage(url: URL(string: review.imageURL)) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 260, height: 200)
                                .clipShape(.rect(cornerRadius: 12))
                                .accessibilityLabel("Photo from a review of \(item.Recipe_Print_As_Name)")
                            }
                        }
                    }
                }

                Text(item.Recipe_Print_As_Name)
                    .font(.title)
                    .bold()
                Text("\(item.Location_Name) · \(item.Menu_Category_Name)")
                    .foregroundStyle(.secondary)
                Text("\(item.Serving_Size) · \(item.Calories) cal · \(item.Protein) protein")
                if !item.Allergens.isEmpty {
                    Text("Allergens: \(item.Allergens)")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                Text(dishReviews.isEmpty ? "No reviews yet" : "⭐️ \(viewModel.averageStars(of: dishReviews).formatted(.number.precision(.fractionLength(1)))) from \(dishReviews.count) reviews")
                    .font(.headline)
                    .padding(.top)

                Button(isWatched ? "Watching" : "Watchlist", systemImage: isWatched ? "bell.fill" : "bell") {
                    if isWatched {
                        viewModel.removeFromWatchlist(item, watchedDishes: watchedDishes, modelContext: modelContext)
                    } else {
                        viewModel.addToWatchlist(item, modelContext: modelContext)
                    }
                }
                .buttonStyle(.glassProminent)
                .foregroundStyle(.white)
            }

            NutritionFactsView(item: item)

            ForEach(dishReviews) { review in
                ReviewView(review: review, photoURL: viewModel.photoURL(of: review, profiles: profiles))
                .swipeActions {
                    if review.ownerUID == Auth.auth().currentUser?.uid {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            Task {
                                await viewModel.deleteData(review)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Add Review", systemImage: "plus") {
                    sheetIsPresented = true
                }
            }
        }
        .sheet(isPresented: $sheetIsPresented) {
            NavigationStack {
                AddReviewView(review: Review(recipeNumber: item.Recipe_Number, dishName: item.Recipe_Print_As_Name))
            }
        }
    }
}

#Preview {
    NavigationStack {
        DishDetailView(item: MenuItem.preview)
            .modelContainer(for: WatchedDish.self, inMemory: true)
    }
}
