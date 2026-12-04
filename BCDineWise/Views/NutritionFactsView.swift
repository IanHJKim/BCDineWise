//
//  NutritionFactsView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI

struct NutritionFactsView: View {
    let item: MenuItem

    struct NutritionRow {
        let name: String
        let amount: String
        let dailyValue: String
        let isIndented: Bool
    }

    var rows: [NutritionRow] {
        return [
            NutritionRow(name: "Total Fat", amount: item.Total_Fat, dailyValue: item.Total_Fat_DV, isIndented: false),
            NutritionRow(name: "Saturated Fat", amount: item.Sat_Fat, dailyValue: item.Sat_Fat_DV, isIndented: true),
            NutritionRow(name: "Trans Fat", amount: item.Trans_Fat, dailyValue: item.Trans_Fat_DV, isIndented: true),
            NutritionRow(name: "Cholesterol", amount: item.Cholesterol, dailyValue: item.Cholesterol_DV, isIndented: false),
            NutritionRow(name: "Sodium", amount: item.Sodium, dailyValue: item.Sodium_DV, isIndented: false),
            NutritionRow(name: "Total Carbohydrate", amount: item.Total_Carb, dailyValue: item.Total_Carb_DV, isIndented: false),
            NutritionRow(name: "Dietary Fiber", amount: item.Dietary_Fiber, dailyValue: item.Dietary_Fiber_DV, isIndented: true),
            NutritionRow(name: "Total Sugars", amount: item.Sugars, dailyValue: item.Sugars_DV, isIndented: true),
            NutritionRow(name: "Added Sugars", amount: item.Added_Sugar, dailyValue: "", isIndented: true),
            NutritionRow(name: "Protein", amount: item.Protein, dailyValue: item.Protein_DV, isIndented: false)
        ]
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Nutrition Facts")
                .font(.title2)
                .bold()
            Text("Servings per Container \(item.Servings_Per_Container)")
            Text("Serving Size \(item.Serving_Size)")
                .bold()

            HStack {
                Text("Calories \(item.Calories)")
                    .font(.headline)
                Spacer()
                Text("% Daily Value")
                    .font(.caption)
            }
            .padding(.top)

            ForEach(rows, id: \.name) { row in
                HStack {
                    Text(row.name)
                        .fontWeight(row.isIndented ? .regular : .bold)
                        .padding(.leading, row.isIndented ? 20 : 0)
                    Spacer()
                    Text(row.amount.isEmpty ? "n/a" : row.amount)
                    Text(row.dailyValue.isEmpty ? "n/a" : "\(row.dailyValue)%")
                        .frame(minWidth: 50, alignment: .trailing)
                }
                .font(.subheadline)
            }
        }
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(.primary)
        }
    }
}

#Preview {
    NutritionFactsView(item: MenuItem.preview)
        .padding()
}
