//
//  HallMenuView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import FirebaseFirestore

struct HallMenuView: View {
    let hall: DiningHall
    let menuItems: [MenuItem]
    @State private var selectedDate = ""
    @State private var selectedMeal = Meal.lunch
    @State private var vegetarianOnly = false
    @State private var veganOnly = false
    @State private var glutenFreeOnly = false
    @FirestoreQuery(collectionPath: "reviews") private var reviews: [Review]

    var hallReviews: [Review] {
        return reviews.filter { $0.recipeNumber == hall.reviewKey }
    }

    var dates: [String] {
        var result: [String] = []
        for item in menuItems {
            if !result.contains(item.Serve_Date) {
                result.append(item.Serve_Date)
            }
        }
        return result
    }

    var mealsServed: [Meal] {
        return Meal.allCases.filter { meal in
            return menuItems.contains { $0.Serve_Date == selectedDate && $0.meal == meal }
        }
    }

    var dishes: [MenuItem] {
        return menuItems.filter {
            $0.Serve_Date == selectedDate && $0.meal == selectedMeal
                && (!vegetarianOnly || $0.Recipe_Web_Codes.contains("VGT") || $0.Recipe_Web_Codes.contains("VGN"))
                && (!veganOnly || $0.Recipe_Web_Codes.contains("VGN"))
                && (!glutenFreeOnly || $0.Recipe_Web_Codes.contains("GF"))
        }
    }

    var body: some View {
        VStack {
            Image(hall.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .clipShape(.rect(cornerRadius: 12))

            Text(hall.name)
                .font(.largeTitle)
                .bold()

            NavigationLink {
                HallReviewsView(hall: hall)
            } label: {
                HStack {
                    RatingSummaryView(reviews: hallReviews)
                        .font(.headline)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                }
            }

            Picker("Date", selection: $selectedDate) {
                ForEach(dates, id: \.self) { date in
                    Text(date)
                        .tag(date)
                }
            }
            .pickerStyle(.menu)

            Picker("Meal", selection: $selectedMeal) {
                ForEach(mealsServed, id: \.self) { meal in
                    Text(meal.rawValue)
                        .tag(meal)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            HStack {
                Toggle("Vegetarian", isOn: $vegetarianOnly)
                Toggle("Vegan", isOn: $veganOnly)
                Toggle("Gluten-free", isOn: $glutenFreeOnly)
            }
            .toggleStyle(.button)
            .buttonStyle(.bordered)
            .padding(.horizontal)

            List {
                ForEach(DishType.allCases, id: \.self) { type in
                    let typeDishes = dishes.filter { $0.dishType == type }
                    if !typeDishes.isEmpty {
                        Section(type.rawValue) {
                            ForEach(typeDishes) { item in
                                NavigationLink {
                                    DishDetailView(item: item)
                                } label: {
                                    MenuItemRowView(item: item, reviews: reviews.filter { $0.recipeNumber == item.Recipe_Number })
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .overlay {
                if dishes.isEmpty {
                    Text("No menu posted for this meal.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(hall.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedDate = dates.first ?? ""
            chooseFirstMeal()
        }
        .onChange(of: selectedDate) {
            chooseFirstMeal()
        }
    }

    func chooseFirstMeal() {
        guard !mealsServed.contains(selectedMeal) else {
            return
        }
        selectedMeal = mealsServed.first ?? .lunch
    }
}

#Preview {
    NavigationStack {
        HallMenuView(hall: DiningHall.all[0], menuItems: [MenuItem.preview])
    }
}
