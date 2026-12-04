//
//  RatingSummaryView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI

struct RatingSummaryView: View {
    let reviews: [Review]

    var body: some View {
        if reviews.isEmpty {
            Text("No ratings yet")
        } else {
            Text("⭐️ \(averageStars(of: reviews).formatted(.number.precision(.fractionLength(1)))) from \(reviews.count) \(reviews.count == 1 ? "student" : "students")")
        }
    }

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
}

#Preview {
    RatingSummaryView(reviews: [Review(stars: 5), Review(stars: 4)])
}
