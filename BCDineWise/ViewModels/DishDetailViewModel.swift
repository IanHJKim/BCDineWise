//
//  DishDetailViewModel.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import Observation
import SwiftData
import FirebaseFirestore

@Observable
class DishDetailViewModel {
    func averageStars(of reviews: [Review]) -> Double {
        guard !reviews.isEmpty else {
            return 0
        }
        var total = 0
        for review in reviews {
            total += review.stars
        }
        return Double(total) / Double(reviews.count)
    }

    func photoURL(of review: Review, profiles: [Profile]) -> String {
        let profile = profiles.first { $0.id == review.ownerUID }
        return profile?.photoURL ?? ""
    }

    func deleteData(_ review: Review) async {
        guard let id = review.id else {
            print("😡 ERROR: Tried to delete a review that has no id.")
            return
        }
        do {
            try await Firestore.firestore().collection("reviews").document(id).delete()
        } catch {
            print("😡 ERROR: Could not delete the review of \(review.dishName). \(error.localizedDescription)")
        }
    }

    func addToWatchlist(_ item: MenuItem, modelContext: ModelContext) {
        modelContext.insert(WatchedDish(recipeNumber: item.Recipe_Number, dishName: item.Recipe_Print_As_Name))
        do {
            try modelContext.save()
        } catch {
            print("😡 ERROR: Could not watch \(item.Recipe_Print_As_Name). \(error.localizedDescription)")
        }
    }

    func removeFromWatchlist(_ item: MenuItem, watchedDishes: [WatchedDish], modelContext: ModelContext) {
        for dish in watchedDishes {
            if dish.recipeNumber == item.Recipe_Number {
                modelContext.delete(dish)
            }
        }
        do {
            try modelContext.save()
        } catch {
            print("😡 ERROR: Could not stop watching \(item.Recipe_Print_As_Name). \(error.localizedDescription)")
        }
    }
}
