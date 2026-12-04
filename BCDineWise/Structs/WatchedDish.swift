//
//  WatchedDish.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import SwiftData

@Model
class WatchedDish {
    var recipeNumber = ""
    var dishName = ""

    init(recipeNumber: String = "", dishName: String = "") {
        self.recipeNumber = recipeNumber
        self.dishName = dishName
    }
}

extension WatchedDish {
    @MainActor
    static var preview: ModelContainer {
        do {
            let container = try ModelContainer(for: WatchedDish.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
            container.mainContext.insert(WatchedDish(recipeNumber: "333110", dishName: "Bao Bun Station"))
            container.mainContext.insert(WatchedDish(recipeNumber: "200790", dishName: "Hot Oatmeal - 12 oz portion"))
            return container
        } catch {
            fatalError("😡 ERROR: Could not create the preview ModelContainer. \(error.localizedDescription)")
        }
    }
}
