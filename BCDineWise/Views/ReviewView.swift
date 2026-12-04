//
//  ReviewView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI

struct ReviewView: View {
    let review: Review
    let photoURL: String

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                if let url = URL(string: photoURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(.circle)
                    .accessibilityLabel("\(review.username)'s profile photo")
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundStyle(.secondary)
                }
                Text(review.username)
                    .font(.headline)
            }

            HStack {
                Text(String(repeating: "⭐️", count: review.stars))
                Text(review.postedOn.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !review.comment.isEmpty {
                Text(review.comment)
            }

            if let url = URL(string: review.imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(height: 200)
                .clipShape(.rect(cornerRadius: 12))
            }
        }
    }
}

#Preview {
    ReviewView(review: Review(recipeNumber: "333110", dishName: "Bao Bun Station", stars: 4,
                              comment: "Pretty good", reviewerEmail: "123@bc.edu"),
               photoURL: "")
        .padding()
}
