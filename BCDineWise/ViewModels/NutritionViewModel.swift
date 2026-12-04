//
//  NutritionViewModel.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import Observation

@Observable
class NutritionViewModel {
    var menuItems: [MenuItem] = []

    func getData() async {
        guard menuItems.isEmpty else {
            return
        }
        let menuLoader = DiningMapViewModel()
        await menuLoader.getData()
        menuItems = menuLoader.menuItems
    }

    func mealsServed(at hall: DiningHall) -> [Meal] {
        let today = Calendar.current.startOfDay(for: Date())
        return Meal.allCases.filter { meal in
            return menuItems.contains { $0.Location_Number == hall.id && $0.serveDay == today && $0.meal == meal }
        }
    }

    func todaysDishes(at hall: DiningHall, meal: Meal) -> [MenuItem] {
        let today = Calendar.current.startOfDay(for: Date())
        var result: [MenuItem] = []
        for item in menuItems {
            if item.Location_Number == hall.id && item.serveDay == today && item.meal == meal {
                let alreadyListed = result.contains { $0.Recipe_Number == item.Recipe_Number }
                if !alreadyListed {
                    result.append(item)
                }
            }
        }
        return result
    }
}
