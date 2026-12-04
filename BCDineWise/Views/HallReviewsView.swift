//
//  HallReviewsView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct HallReviewsView: View {
    let hall: DiningHall
    @FirestoreQuery(collectionPath: "reviews") private var reviews: [Review]
    @FirestoreQuery(collectionPath: "profiles") private var profiles: [Profile]
    @State private var sheetIsPresented = false

    var hallReviews: [Review] {
        return reviews.filter { $0.recipeNumber == hall.reviewKey }
    }

    var hasRated: Bool {
        return hallReviews.contains { $0.ownerUID == Auth.auth().currentUser?.uid }
    }

    var body: some View {
        List {
            VStack(alignment: .leading) {
                RatingSummaryView(reviews: hallReviews)
                    .font(.headline)
                    .padding(.bottom)

                Button(hasRated ? "Rated" : "Rate This Hall", systemImage: hasRated ? "star.fill" : "star") {
                    sheetIsPresented = true
                }
                .buttonStyle(.glassProminent)
                .foregroundStyle(.white)
                .disabled(hasRated)
            }

            ForEach(hallReviews) { review in
                ReviewView(review: review, photoURL: photoURL(of: review))
                .swipeActions {
                    if review.ownerUID == Auth.auth().currentUser?.uid {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            deleteData(review)
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("\(hall.name) Ratings")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $sheetIsPresented) {
            NavigationStack {
                AddReviewView(review: Review(recipeNumber: hall.reviewKey, dishName: hall.name))
            }
        }
    }

    func photoURL(of review: Review) -> String {
        let profile = profiles.first { $0.id == review.ownerUID }
        return profile?.photoURL ?? ""
    }

    func deleteData(_ review: Review) {
        guard let id = review.id else {
            print("😡 ERROR: Tried to delete a rating that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection("reviews").document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete the rating of \(review.dishName). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        HallReviewsView(hall: DiningHall.all[0])
    }
}
