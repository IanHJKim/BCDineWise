//
//  NutritionView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI

struct NutritionView: View {
    @State private var viewModel = NutritionViewModel()
    @State private var selectedHall = DiningHall.all[0]
    @State private var selectedMeal = Meal.lunch
    @State private var selectedNutrient = Nutrient.calories
    @State private var highestFirst = true

    var sortedDishes: [MenuItem] {
        let dishes = viewModel.todaysDishes(at: selectedHall, meal: selectedMeal)
        return dishes.sorted { first, second in
            if highestFirst {
                return first.amount(of: selectedNutrient) > second.amount(of: selectedNutrient)
            } else {
                return first.amount(of: selectedNutrient) < second.amount(of: selectedNutrient)
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                VStack {
                    Picker("Dining Hall", selection: $selectedHall) {
                        ForEach(DiningHall.all) { hall in
                            Text(hall.name)
                                .tag(hall)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Time", selection: $selectedMeal) {
                        ForEach(viewModel.mealsServed(at: selectedHall), id: \.self) { meal in
                            Text(meal.rawValue)
                                .tag(meal)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Sort By", selection: $selectedNutrient) {
                        ForEach(Nutrient.allCases, id: \.self) { nutrient in
                            Text(nutrient.rawValue)
                                .tag(nutrient)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Order", selection: $highestFirst) {
                        Text("High → Low")
                            .tag(true)
                        Text("Low → High")
                            .tag(false)
                    }
                    .pickerStyle(.menu)
                }
                .listRowSeparator(.hidden)

                if !viewModel.menuItems.isEmpty && sortedDishes.isEmpty {
                    Text("\(selectedHall.name) has nothing on BC's menu for \(selectedMeal.rawValue) today.")
                        .foregroundStyle(.secondary)
                }

                ForEach(sortedDishes) { item in
                    NavigationLink {
                        DishDetailView(item: item)
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(item.Recipe_Print_As_Name)
                                    .font(.headline)
                                Text(item.Menu_Category_Name)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(item.amountText(of: selectedNutrient))
                                .font(.headline)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Nutrition")
            .navigationSubtitle("Today's dishes")
            .overlay {
                if viewModel.menuItems.isEmpty {
                    ProgressView("Loading menus…")
                }
            }
            .task {
                await viewModel.getData()
            }
            .onChange(of: selectedHall) {
                chooseFirstMeal()
            }
            .onChange(of: viewModel.menuItems.count) {
                chooseFirstMeal()
            }
        }
    }

    func chooseFirstMeal() {
        let mealsServed = viewModel.mealsServed(at: selectedHall)
        guard !mealsServed.contains(selectedMeal) else {
            return
        }
        selectedMeal = mealsServed.first ?? .lunch
    }
}

#Preview {
    NutritionView()
}
