//
//  MenuItemRowView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI

struct MenuItemRowView: View {
    let item: MenuItem
    let reviews: [Review]

    var body: some View {
        VStack(alignment: .leading) {
            Text(item.Recipe_Print_As_Name)
                .font(.headline)
            RatingSummaryView(reviews: reviews)
                .font(.caption)
            Text("\(item.Menu_Category_Name) · \(item.Calories) cal")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if !item.web_codes_fullnames.isEmpty {
                Text(item.web_codes_fullnames.split(separator: ",").joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.green)
            }
        }
    }
}

#Preview {
    MenuItemRowView(item: MenuItem.preview, reviews: [Review(stars: 5), Review(stars: 4)])
}
