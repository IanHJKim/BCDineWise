//
//  MenuItem.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation

enum Meal: String, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case lateNight = "Late Night"
    case grabAndGo = "Grab & Go"
    case other = "Other"
}

enum DishType: String, CaseIterable {
    case other = "Other"
    case soup = "Soup"
    case sandwich = "Sandwich"
    case pizza = "Pizza"
    case pasta = "Pasta"
    case bar = "Bar"
    case burger = "Burger"
    case salad = "Salad"
    case breakfast = "Breakfast"
    case side = "Side"
    case dessert = "Dessert"
    case smoothie = "Smoothie"
}

enum Nutrient: String, CaseIterable {
    case calories = "Calories"
    case protein = "Protein"
    case carbs = "Carbs"
    case sugars = "Sugars"
    case fiber = "Fiber"
}

struct MenuItem: Codable, Identifiable {
    let id = UUID().uuidString
    var Serve_Date: String
    var Meal_Name: String
    var Location_Number: String
    var Location_Name: String
    var Menu_Category_Name: String
    var Recipe_Number: String
    var Recipe_Print_As_Name: String
    var Allergens: String
    var Recipe_Web_Codes: String
    var web_codes_fullnames: String
    var Serving_Size: String
    var Calories: String
    var Protein: String

    var Servings_Per_Container = ""
    var Total_Fat = ""
    var Total_Fat_DV = ""
    var Sat_Fat = ""
    var Sat_Fat_DV = ""
    var Trans_Fat = ""
    var Trans_Fat_DV = ""
    var Cholesterol = ""
    var Cholesterol_DV = ""
    var Sodium = ""
    var Sodium_DV = ""
    var Total_Carb = ""
    var Total_Carb_DV = ""
    var Dietary_Fiber = ""
    var Dietary_Fiber_DV = ""
    var Sugars = ""
    var Sugars_DV = ""
    var Added_Sugar = ""
    var Protein_DV = ""

    enum CodingKeys: CodingKey {
        case Serve_Date, Meal_Name, Location_Number, Location_Name, Menu_Category_Name
        case Recipe_Number, Recipe_Print_As_Name, Allergens, Recipe_Web_Codes
        case web_codes_fullnames, Serving_Size, Calories, Protein
        case Servings_Per_Container, Total_Fat, Total_Fat_DV, Sat_Fat, Sat_Fat_DV, Trans_Fat, Trans_Fat_DV
        case Cholesterol, Cholesterol_DV, Sodium, Sodium_DV, Total_Carb, Total_Carb_DV
        case Dietary_Fiber, Dietary_Fiber_DV, Sugars, Sugars_DV, Added_Sugar, Protein_DV
    }

    var meal: Meal {
        switch Meal_Name.lowercased() {
        case "breakfast":
            return .breakfast
        case "lunch":
            return .lunch
        case "dinner":
            return .dinner
        case "late night":
            return .lateNight
        case "grab & go", "grab and go":
            return .grabAndGo
        default:
            return .other
        }
    }

    var serveDay: Date? {
        let parts = Serve_Date.split(separator: "/")
        guard parts.count == 3, let month = Int(parts[0]), let day = Int(parts[1]), let year = Int(parts[2]) else {
            print("😡 ERROR: Could not read the date \(Serve_Date)")
            return nil
        }
        var pieces = DateComponents()
        pieces.year = year
        pieces.month = month
        pieces.day = day
        return Calendar.current.date(from: pieces)
    }

    var dishType: DishType {
        if nameContains(anyOf: [" bar "]) {
            return .bar
        }
        if nameContains(anyOf: ["burger"]) {
            return .burger
        }
        if nameContains(anyOf: ["pizza", "flatbread", "calzone"]) {
            return .pizza
        }
        if nameContains(anyOf: ["french toast", "pancake", "waffle", "omelet", "scrambled", "oatmeal", "overnight oat", "cereal", "parfait", "hash brown", "breakfast potato"]) {
            return .breakfast
        }
        if nameContains(anyOf: ["sandwich", "panini", "wrap", "grilled cheese", "melt", "club", "blt", "quesadilla", "bagel", " sub ", "hoagie", "pita", "toast"]) {
            return .sandwich
        }
        if nameContains(anyOf: ["soup", "chowder", "bisque", "stew", "gumbo", " chili with "]) || Recipe_Print_As_Name.lowercased().hasSuffix("chili") {
            return .soup
        }
        if nameContains(anyOf: ["salad"]) {
            return .salad
        }
        if nameContains(anyOf: ["pasta", "penne", "linguine", "ravioli", "lasagna", "ziti", "spaghetti", "tortellini", "gnocchi", "macaroni", "mac and cheese", "mac n cheese", "noodle", "lo mein", "pad thai"]) {
            return .pasta
        }
        if nameContains(anyOf: [" egg ", " eggs ", "bacon", "sausage", "yogurt"]) {
            return .breakfast
        }
        if nameContains(anyOf: ["cookie", "croissant", "muffin", "brownie", "cake", "donut", "scone", "danish", "sundae", "cinnamon bun"]) {
            return .dessert
        }
        if nameContains(anyOf: ["smoothie", "shake", "agua fresca"]) {
            return .smoothie
        }
        if nameContains(anyOf: ["rice", "fries", "potato", "vegetable", "broccoli", "fruit", "beans", "corn", "grape", "edamame", "tots", "puffs", "plantain"]) {
            return .side
        }
        return .other
    }

    func text(of nutrient: Nutrient) -> String {
        switch nutrient {
        case .calories:
            return Calories
        case .protein:
            return Protein
        case .carbs:
            return Total_Carb
        case .sugars:
            return Sugars
        case .fiber:
            return Dietary_Fiber
        }
    }

    func amount(of nutrient: Nutrient) -> Double {
        let digits = text(of: nutrient).filter { $0.isNumber || $0 == "." }
        guard let number = Double(digits) else {
            return 0
        }
        return number
    }

    func amountText(of nutrient: Nutrient) -> String {
        let value = text(of: nutrient)
        guard !value.isEmpty else {
            return "n/a"
        }
        return nutrient == .calories ? "\(value) cal" : value
    }

    func nameContains(anyOf words: [String]) -> Bool {
        let name = " " + Recipe_Print_As_Name.lowercased() + " "
        return words.contains { name.contains($0) }
    }
}

enum Week {
    static var end: Date {
        let today = Calendar.current.startOfDay(for: Date())
        let weekday = Calendar.current.component(.weekday, from: today)
        let daysUntilMonday = weekday == 1 ? 1 : 9 - weekday
        guard let monday = Calendar.current.date(byAdding: .day, value: daysUntilMonday, to: today) else {
            print("😡 ERROR: Could not work out next Monday from \(today)")
            return today
        }
        return monday
    }

    static var lastSunday: Date {
        let today = Calendar.current.startOfDay(for: Date())
        let weekday = Calendar.current.component(.weekday, from: today)
        guard let sunday = Calendar.current.date(byAdding: .day, value: -(weekday - 1), to: today) else {
            print("😡 ERROR: Could not work out last Sunday from \(today)")
            return today
        }
        return sunday
    }
}

struct SavedMenu: Codable {
    var downloadedOn = Date()
    var items: [MenuItem] = []
}

extension MenuItem {
    static let preview = MenuItem(Serve_Date: "12/03/2026", Meal_Name: "DINNER", Location_Number: "21",
                                  Location_Name: "Lower Live", Menu_Category_Name: "Beacon Street",
                                  Recipe_Number: "333110", Recipe_Print_As_Name: "Bao Bun Station",
                                  Allergens: "Milk, Eggs, Soybeans, Wheat", Recipe_Web_Codes: "VGT",
                                  web_codes_fullnames: "Vegetarian", Serving_Size: "2 Each",
                                  Calories: "916", Protein: "21.9g")
}
